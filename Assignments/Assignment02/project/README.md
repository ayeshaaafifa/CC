# Assignment 02: Multi-Tier Web Stack with Terraform and Nginx

## Architecture

```
                 Internet
                    |
            Internet Gateway
                    |
  VPC 10.0.0.0/16 (ap-southeast-1)
  Public subnet 10.0.10.0/24 (ap-southeast-1a)
                    |
        Nginx proxy (HTTPS, cache, rate limit)
          |              |               |
    web-1 (primary) web-2 (primary) web-3 (backup)
```

The VPC `aws_vpc.myapp_vpc` is defined in the root `main.tf`. Its `id` and `default_route_table_id` are passed to the networking module. The module creates the public subnet and Internet Gateway, and adds a `0.0.0.0/0` route to the VPC's main route table. The public subnet uses this table to reach the internet.

## Prerequisites

- GitHub Codespace with Terraform and AWS CLI
- AWS lab account configured for `ap-southeast-1`
- SSH key pair at `~/.ssh/id_ed25519`

## Deployment

```bash
cp terraform.tfvars.example terraform.tfvars   # edit env_prefix
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=assignment02.tfplan
terraform apply assignment02.tfplan
terraform output
```

## Modules

| Module | Inputs | Outputs |
|---|---|---|
| networking | vpc_id, default_route_table_id, subnet_cidr_block, availability_zone, env_prefix | vpc_id, subnet_id, igw_id, route_table_id |
| security | vpc_id, env_prefix, my_ip | nginx_sg_id, backend_sg_id |
| webserver | env_prefix, instance_name, instance_type, ami_id, availability_zone, subnet_id, security_group_id, public_key, script_path, instance_suffix, common_tags | instance_id, public_ip, private_ip |

## Security group rules

| Group | Port | Source | Outbound |
|---|---|---|---|
| Nginx | 22 | Codespace IP /32 | All |
| Nginx | 80, 443 | 0.0.0.0/0 | All |
| Backends | 22 | Codespace IP /32 | All |
| Backends | 80 | Nginx security group | All |

## Backend configuration

After deployment, edit `/etc/nginx/nginx.conf` on the proxy and set the private IPs from `terraform output`:

```nginx
upstream backend_servers {
    zone backends 64k;
    server <web-1-private-ip>:80 max_fails=1 fail_timeout=5s;
    server <web-2-private-ip>:80 max_fails=1 fail_timeout=5s;
    server <web-3-private-ip>:80 backup max_fails=1 fail_timeout=5s;
}
```

Then run `sudo nginx -t && sudo systemctl restart nginx`.

## Error pages and rate limiting

These were configured on the proxy after deployment.

- Custom 404, 502 and 503 pages are in `/usr/share/nginx/errors/`, with settings in `/etc/nginx/errors.inc`.
- `/` is limited to 2 requests per second per client IP (burst 5). Rejected requests get HTTP 429.

## Health monitoring

Copy `scripts/health-check.sh` to the proxy and run:

```bash
bash health-check.sh <web-1-private-ip> <web-2-private-ip> <web-3-private-ip>
```

It checks each backend about every 30 seconds and logs OK, ALERT and RECOVERY entries. It does not restart services automatically.

## Tests

| Test | Result |
|---|---|
| HTTPS health check | Nginx is healthy |
| Load balancing on `/backend-check` | web-1 and web-2 alternate |
| Cache | MISS, then HIT |
| Both primaries stopped | web-3 responds |
| HTTP request to `/` | 301 redirect to HTTPS |
| Burst of 20 requests | 200 and 429 responses |

## Log locations

- `/var/log/nginx/access.log`
- `/var/log/nginx/error.log`
- `/var/log/cloud-init-output.log`
- `~/backend-health.log`

## Troubleshooting

- **SSH times out:** the Codespace IP may have changed. Run `terraform plan`, check that only security group rules change, then apply.
- **502 error:** check the upstream private IPs, the backend security group and `systemctl is-active httpd`.
- **`nginx -t` fails:** check for duplicated directives.
- **No cache HIT:** repeat exactly the same URL on `/`.

## Backup test and limitations

The test shows that web-3 takes over only when both primary backends are unavailable. It does not make the whole system highly available. The single Nginx proxy and the single Availability Zone are still single points of failure.