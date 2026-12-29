# Highly available web servers behind an Application Load Balancer

Two nginx servers run in separate Availability Zones behind a single load balancer address. I stopped one of them to test failover, and the site kept running on the other after a short window of errors.

I built this in the AWS console in `eu-north-1` (Stockholm) during the CoderCo DevOps Academy, on top of the VPC from [assignment 1](../assignment-1-vpc).

## Architecture

```mermaid
flowchart TB
    user((Internet))
    alb[Application Load Balancer<br/>devops-alb, HTTP:80]

    subgraph vpc[devops-vpc 10.0.0.0/16]
        alb
        subgraph a[eu-north-1a: public-subnet 10.0.1.0/24]
            w1[web-server-1<br/>nginx]
        end
        subgraph b[eu-north-1b: public-subnet-b 10.0.3.0/24]
            w2[web-server-2<br/>nginx]
        end
    end

    user -->|HTTP 80| alb
    alb -->|web-tg| w1
    alb -->|web-tg| w2
```

The servers only accept HTTP from the load balancer's security group. Nobody can go around the load balancer and open them directly.

## Resources

| Resource | Setup |
| --- | --- |
| Subnets | `public-subnet` in `eu-north-1a` and a new `public-subnet-b` (`10.0.3.0/24`) in `eu-north-1b` |
| Security groups | `alb-sg` allows HTTP from anywhere, `web-sg` allows HTTP from `alb-sg` only |
| EC2 | Two `t3.micro` servers with Ubuntu 24.04, one in each zone. nginx is installed at first boot with [user data](user-data.sh) |
| Target group | `web-tg`, HTTP port 80, health check on `/` every 30 seconds |
| Load balancer | `devops-alb`, internet-facing, in both public subnets, listener on HTTP:80 |

![Both servers running, one in each zone](screenshots/01-instances.png)

![Target group settings](screenshots/02-target-group.png)

## Testing

Both targets passed their health checks, so I opened the load balancer address and refreshed until I had an answer from each server.

![Both targets healthy](screenshots/03-targets-healthy.png)

![Answer from web-server-1](screenshots/04-web-server-1.png)

![Answer from web-server-2](screenshots/05-web-server-2.png)

### Stopping a server

I stopped `web-server-1` and kept refreshing. The first thing I got was a `504 Gateway Time-out`. The health check runs every 30 seconds and has to fail twice before a target is marked unhealthy, so requests can still hit a dead server for a short while. After that, `web-server-2` answered every request.

![web-server-1 stopped, web-server-2 running](screenshots/06-server-1-stopped.png)

In production I would shorten the health check interval to make that window smaller.

## Problems I ran into

My new subnet ended up in `eu-north-1a`, the same zone as the first one, because I had left the Availability Zone on "No preference". I caught it when I was about to launch the second server, then deleted the subnet and recreated it in `eu-north-1b`.

Later the page would not open in Brave (`ERR_CONNECTION_CLOSED`) although both targets were healthy. The address answered from another network and opened fine in Edge, which ruled out AWS and pointed to my browser.

## Clean up

I deleted the load balancer and both servers after testing, since they are billed for as long as they run. The VPC, subnets and security groups are free, so I kept them for the next labs.
