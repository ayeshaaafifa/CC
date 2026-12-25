import os
from fpdf import FPDF
from PIL import Image

BASE = "/workspaces/CC/Assignments/Assignment02"
if not os.path.isdir(BASE):
    BASE = "Assignments/Assignment02"


def shots(prefix, items):
    return [(f"{prefix}_{name}.png", caption) for name, caption in items]


TASKS = [
    ("Task 1: Project and Networking",
     "The VPC is defined in root main.tf. Modules create the public subnet, "
     "Internet Gateway, default route and security groups.",
     shots("assignment_part1", [
         ("project_structure", "Project files and modules"),
         ("gitignore", "Git ignore rules"),
         ("variables_tf", "Variables and CIDR validation"),
         ("terraform_tfvars", "Region and instance settings"),
         ("networking_module_main", "Subnet, gateway and default route"),
         ("networking_module_outputs", "Networking outputs"),
         ("security_module", "Security group code"),
         ("security_groups_console", "Deployed inbound rules"),
         ("locals_tf", "SSH source IP, tags and backends")])),
    ("Task 2: Webserver Module",
     "One reusable module creates the Nginx proxy and three Apache backends.",
     shots("assignment_part2", [
         ("webserver_module_variables", "Module inputs"),
         ("webserver_module_main", "EC2, key pair, tags and User Data"),
         ("webserver_module_outputs", "Module outputs"),
         ("main_tf_modules", "Module calls and security groups")])),
    ("Task 3: User Data Scripts",
     "Apache pages identify each backend using IMDSv2. Nginx provides HTTPS, "
     "load balancing and caching.",
     shots("assignment_part3", [
         ("apache_script", "Apache script"),
         ("backend_webpage", "Backend page"),
         ("nginx_script", "Nginx script"),
         ("nginx_default_page", "Nginx health check")])),
    ("Task 4: Deployment",
     "The Terraform plan was reviewed, applied and checked in the AWS Console "
     "(ap-southeast-1).",
     shots("assignment_part4", [
         ("ssh_keygen", "SSH key"),
         ("terraform_init", "terraform init"),
         ("terraform_validate", "terraform validate"),
         ("terraform_plan", "terraform plan"),
         ("terraform_apply", "terraform apply"),
         ("terraform_output", "Terraform outputs"),
         ("outputs_json", "JSON outputs"),
         ("aws_vpc", "VPC"),
         ("aws_subnet", "Subnet and route"),
         ("aws_security_groups", "Security groups"),
         ("aws_instances", "EC2 instances")])),
    ("Task 5: Nginx Tests",
     "web-1 and web-2 are primaries and web-3 is the backup. A new cached URL "
     "gives MISS then HIT. The logs record upstream addresses, cache status "
     "and failed connections.",
     shots("assignment_part5", [
         ("ssh_nginx", "SSH to Nginx"),
         ("nginx_conf_updated", "Backend private IPs"),
         ("nginx_test", "Configuration test"),
         ("nginx_restart", "Nginx restarted"),
         ("ssl_warning", "HTTPS check"),
         ("web1_response", "web-1 response"),
         ("web2_response", "web-2 response"),
         ("load_balancing_demo", "Load balancing"),
         ("cache_miss", "Cache MISS"),
         ("cache_hit", "Cache HIT"),
         ("cache_directory", "Cache directory"),
         ("access_log_cache", "Cache status in access log"),
         ("web1_stopped", "web-1 stopped"),
         ("web2_stopped", "web-2 stopped"),
         ("backup_activated", "Backup web-3 responding"),
         ("nginx_error_log", "Upstream failures"),
         ("services_restored", "Primaries restored"),
         ("ssl_certificate", "Certificate subject and SAN"),
         ("security_headers", "Security headers and timing"),
         ("http_redirect", "HTTP to HTTPS redirect"),
         ("error_log_analysis", "Error log"),
         ("access_log_analysis", "Access log")])),
    ("Task 6: Error Pages, Rate Limit and Health Monitoring",
     "Custom error pages, HTTP 429 rate limiting and a backend health monitor.",
     shots("task6", [
         ("custom_404", "Custom 404 page"),
         ("custom_502", "Custom 502 page"),
         ("rate_limit_config", "Rate limit configuration"),
         ("rate_limit_test", "HTTP 429 result"),
         ("health_check_script", "Health check script"),
         ("health_log", "Health log")])),
    ("Task 7: Documentation and Cleanup",
     "The project was documented and the AWS resources were destroyed.",
     shots("assignment_part6", [
         ("readme", "Project README"),
         ("terraform_destroy_prompt", "Destroy summary"),
         ("terraform_destroy_complete", "Destroy complete"),
         ("aws_instances_destroyed", "No active instances"),
         ("empty_state", "Empty Terraform state")])),
]

pdf = FPDF()


def text(content, size=11, style="", font="Helvetica"):
    pdf.set_font(font, style, size)
    pdf.multi_cell(0, size * 0.5, content, new_x="LMARGIN", new_y="NEXT")
    pdf.ln(2)


pdf.add_page()
text("Assignment 02: Multi-Tier Web Stack with Terraform and Nginx", 16, "B")
text("Name: Ayesha Afifa\n"
     "Registration: FA24B1-SE-001\n"
     "Course: Cloud Computing (BSE-410), Section A\n"
     "GitHub: ayeshaaafifa\n"
     "Folder: https://github.com/ayeshaaafifa/CC/tree/main/Assignments/Assignment02")
text("Architecture", 13, "B")
text("Internet --HTTPS 443--> Nginx (proxy + cache)\n"
     "                          |--HTTP 80--> web-1 (primary)\n"
     "                          |--HTTP 80--> web-2 (primary)\n"
     "                          '--backup---> web-3", 10, "", "Courier")
text("Deployment: terraform init, validate, plan and apply from GitHub "
     "Codespaces. Limitation: one proxy in one Availability Zone is a single "
     "point of failure.")

count, missing = 0, []
for title, note, images in TASKS:
    pdf.add_page()
    text(title, 14, "B")
    text(note)
    for filename, caption in images:
        path = f"{BASE}/screenshots/{filename}"
        if not os.path.exists(path):
            missing.append(filename)
            continue
        with Image.open(path) as image:
            image_w, image_h = image.size
        width, height = 190, 190 * image_h / image_w
        if height > 120:
            width, height = 120 * image_w / image_h, 120
        if pdf.get_y() + height + 14 > pdf.h - 15:
            pdf.add_page()
        top = pdf.get_y()
        pdf.image(path, x=10 + (190 - width) / 2, y=top, w=width, h=height)
        pdf.set_y(top + height + 2)
        count += 1
        text(f"Figure {count}: {caption}", 9, "I")

pdf.add_page()
text("Troubleshooting", 14, "B")
text("- /workspaces/CC did not exist on the local Ubuntu machine: the commands "
     "were moved to GitHub Codespaces.\n"
     "- aws and terraform were not found in the Codespace: both were installed.\n"
     "- Wrong screenshot filenames were corrected to match the required list.")
text("References", 14, "B")
text("AWS documentation: Regions and Availability Zones, security groups, route "
     "tables, IMDSv2, SSH host fingerprints.\n"
     "HashiCorp Terraform documentation: modules, templatefile, state.\n"
     "Nginx documentation: upstream, reverse proxy and cache, rate limiting.\n"
     "curl documentation: TLS certificate verification.")

pdf.output(f"{BASE}/Assignment02_Solution.pdf")
print("Figures:", count, "Missing:", missing)
