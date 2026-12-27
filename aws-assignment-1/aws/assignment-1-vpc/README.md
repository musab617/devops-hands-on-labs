# AWS VPC with public and private subnets

A custom network on AWS with one server that is reachable from the internet and one that is not. The private server can still reach the internet through a NAT Gateway, for example to download updates.

Built in the AWS console in `eu-north-1` (Stockholm) as part of the CoderCo DevOps Academy.

## Architecture

```mermaid
flowchart TB
    me[My computer]
    net((Internet))
    igw[Internet Gateway<br/>devops-igw]

    subgraph vpc[devops-vpc 10.0.0.0/16]
        subgraph pub[public-subnet 10.0.1.0/24]
            bastion[public-server<br/>bastion host]
            nat[NAT Gateway<br/>devops-nat + Elastic IP]
        end
        subgraph priv[private-subnet 10.0.2.0/24]
            private[private-server<br/>no public IP]
        end
    end

    me -->|SSH, my IP only| igw
    igw --> bastion
    bastion -->|SSH| private
    private -->|outbound only| nat
    nat --> igw
    igw --> net
```

## What I built

| Resource | Setup |
| --- | --- |
| VPC | `devops-vpc`, `10.0.0.0/16` |
| Subnets | `public-subnet` (`10.0.1.0/24`) and `private-subnet` (`10.0.2.0/24`) |
| Internet Gateway | `devops-igw`, attached to the VPC |
| NAT Gateway | `devops-nat` in the public subnet, with an Elastic IP |
| Route tables | `public-rt` sends `0.0.0.0/0` to the Internet Gateway, `private-rt` sends it to the NAT Gateway |
| Security groups | `public-sg` allows SSH and HTTP from my IP only, `private-sg` allows SSH from `public-sg` only |
| EC2 | Two `t3.micro` servers with Ubuntu 24.04, SSH key login |

![Resource map of the VPC](screenshots/03-resource-map.png)

![Subnets](screenshots/00-subnets.png)

![Running instances](screenshots/04-instances.png)

## Testing

The private server has no public IP, so I connect through the public server (a bastion host):

```bash
ssh -J ubuntu@<public-server-ip> ubuntu@<private-server-ip>
```

**Before the NAT Gateway:** the private server could not reach the internet. All packets were lost.

![Ping fails before NAT](screenshots/01-private-before-nat.png)

**After the NAT Gateway and `private-rt`:** ping works, and `checkip.amazonaws.com` returns the Elastic IP of the NAT Gateway.

![Ping works after NAT](screenshots/02-private-after-nat.png)

## What I learned

- A subnet is public because its route table points to an Internet Gateway, not because of its name.
- The NAT Gateway must be in the public subnet, even though the private subnet uses it.
- A security group can allow traffic from another security group. The rule keeps working if the server gets a new IP.
- A NAT Gateway allows connections out, but nobody on the internet can start a connection in.

## Challenges

- I removed the outbound rule from a security group by mistake. Without it, the server could not start any connections out, so I added it back before launching.
- SSH is only open to my IP. If my IP changes, for example when I turn on a VPN, the rule has to be updated.

## Clean up

The EC2 servers, NAT Gateway and Elastic IP cost money while they exist, so I deleted them after testing. The VPC, subnets, route tables and security groups are free and are reused in the next assignment.
