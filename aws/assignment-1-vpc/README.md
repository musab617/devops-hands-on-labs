# Secure AWS network with public and private subnets

A custom VPC with two servers. One is reachable from the internet and acts as a bastion host. The other has no public IP: the only way in is SSH through the bastion, and it reaches the internet for updates through a NAT Gateway.

I built this in the AWS console in `eu-north-1` (Stockholm) during the CoderCo DevOps Academy.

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

## Resources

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

I logged in to the private server by jumping through the bastion:

```bash
ssh -J ubuntu@<public-server-ip> ubuntu@<private-server-ip>
```

Without a NAT Gateway the server was fully cut off from the internet, and every ping was lost.

![Ping fails before NAT](screenshots/01-private-before-nat.png)

Then I added the NAT Gateway and pointed `private-rt` at it. Ping worked, and `checkip.amazonaws.com` returned the Elastic IP of the NAT Gateway, so the outbound traffic really goes that way.

![Ping works after NAT](screenshots/02-private-after-nat.png)

## Design choices

- The NAT Gateway sits in the public subnet because it needs the route to the Internet Gateway itself.
- `private-sg` allows SSH from `public-sg` instead of from an IP address, so the rule still works if the bastion gets a new IP.
- SSH to the bastion is open to my IP only. The downside is that the rule has to be updated when my IP changes, for example when I turn on a VPN.

## A mistake I caught

While setting up a security group I removed its outbound rule. The server would not have been able to start any connections out, so I added the rule back before launching.

## Clean up

I deleted the servers, the NAT Gateway and the Elastic IP after testing, since AWS bills for them as long as they exist. The rest of the network is free, and I reused it for the [load balancer lab](../assignment-2-alb).
