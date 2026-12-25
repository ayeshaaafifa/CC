
## Apply record
- Recorded (UTC): 2026-12-25T18:02:14Z
- Apply commit: 84d4fd9e8fddaf645bfaa4f16eb931fb34d02967
- Operator: Ayesha Afifa
- Collection start (UTC): recorded by the collection playbook

```
servers = {
  "app1" = {
    "instance_id" = "i-05dc8e7fc03c3da4d"
    "private_ip" = "10.10.1.252"
    "public_ip" = "47.128.248.111"
    "role" = "app"
  }
  "app2" = {
    "instance_id" = "i-0b71d3f566ae1b31e"
    "private_ip" = "10.10.1.205"
    "public_ip" = "47.129.144.166"
    "role" = "app"
  }
  "collector" = {
    "instance_id" = "i-00a2bd8bac235d696"
    "private_ip" = "10.10.1.84"
    "public_ip" = "13.212.235.205"
    "role" = "collector"
  }
}
vpc_id = "vpc-004bcad2768386736"
```
- Collection start (UTC): 20261225T184514Z (phase: baseline)
- Collection start (UTC): 20261225T185325Z (phase: incident)
- Collection start (UTC): 20261225T190340Z (phase: post-remediation)
