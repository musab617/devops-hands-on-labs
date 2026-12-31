# DevOps hands-on labs

AWS and Linux labs I built, tested and documented myself, with architecture diagrams, screenshots and the problems I solved.

| Lab | What I did | Tech |
|---|---|---|
| [AWS infrastructure as code](https://github.com/musab617/terraform-aws-ecs) | Built a network, load balancer and container app with one command, 18 resources in Terraform | Terraform, AWS, ECS Fargate, ALB, IAM |
| [Highly available web tier](aws/assignment-2-alb) | Ran two servers in separate zones behind a load balancer, and tested failover by stopping one | AWS, ALB, EC2, health checks, nginx |
| [Secure cloud network](aws/assignment-1-vpc) | Kept a private server off the public internet, reachable only through a bastion host | AWS, VPC, NAT Gateway, SSH, security groups |
| [Containerized web app](https://github.com/musab617/docker-flask-redis) | Load balanced three containers and kept the data when they were removed | Docker Compose, Python, Flask, Redis, nginx |
| [Service monitoring](https://github.com/musab617/nginx-vakt) | Wrote a script that restarts nginx automatically if it goes down | Bash, Linux, cron, systemd |

Notes: [troubleshooting](troubleshooting.md), [Linux](linux.md), [networking](networking.md)
