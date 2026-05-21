# Troubleshooting Guide

This guide provides solutions to common issues encountered when deploying and operating the AWS Scalable Web Application.

## Table of Contents
- [Networking Issues](#networking-issues)
- [EC2 Issues](#ec2-issues)
- [Load Balancer Issues](#load-balancer-issues)
- [Auto Scaling Issues](#auto-scaling-issues)
- [Database Issues](#database-issues)
- [Security Issues](#security-issues)
- [Performance Issues](#performance-issues)
- [CloudFront Issues](#cloudfront-issues)
- [Monitoring Issues](#monitoring-issues)

---

## Networking Issues

### Issue: EC2 Instances Cannot Connect to Internet

**Symptoms:**
- Instances cannot download packages
- User data script fails
- Cannot reach external APIs

**Possible Causes:**
1. NAT Gateway not configured correctly
2. Route tables missing NAT Gateway route
3. NAT Gateway in different AZ than instance
4. NAT Gateway out of capacity

**Solutions:**

1. **Check NAT Gateway Status**
   ```
   - Navigate to VPC → NAT Gateways
   - Verify NAT Gateway is in "Available" state
   - Check for "Insufficient capacity" status
   ```

2. **Verify Route Table Configuration**
   ```
   - Check private subnet route table
   - Verify route: 0.0.0.0/0 → NAT Gateway
   - Ensure route table is associated with private subnets
   ```

3. **Check AZ Alignment**
   ```
   - Verify NAT Gateway is in same AZ as EC2 instance
   - If not, create NAT Gateway in correct AZ
   ```

4. **Test Connectivity**
   ```
   - Use Session Manager to connect to instance
   - Run: curl -I https://www.google.com
   - Check firewall/security groups
   ```

### Issue: Cannot Access Application via ALB

**Symptoms:**
- ALB DNS name returns 503 errors
- Connection timeout
- "Service Unavailable" errors

**Possible Causes:**
1. Security groups blocking traffic
2. Target group has no healthy targets
3. Health checks failing
4. ALB not in correct subnets

**Solutions:**

1. **Check Security Groups**
   ```
   - Verify ALB security group allows HTTP/HTTPS from internet
   - Verify EC2 security group allows HTTP from ALB security group
   - Check for conflicting rules
   ```

2. **Verify Target Health**
   ```
   - Navigate to EC2 → Target Groups
   - Check Targets tab
   - Verify targets are "healthy"
   - If unhealthy, check instance logs
   ```

3. **Review Health Check Configuration**
   ```
   - Check health check path is correct
   - Verify health check interval and timeout
   - Test health check from instance
   ```

4. **Check ALB Subnets**
   ```
   - Verify ALB is in public subnets
   - Check route tables have internet access
   - Verify subnet has at least 8 available IP addresses
   ```

---

## EC2 Issues

### Issue: EC2 Instance Not Starting

**Symptoms:**
- Instance stuck in "pending" state
- Instance goes to "terminated" state
- No SSH/Session Manager access

**Possible Causes:**
1. Invalid AMI
2. Insufficient capacity
3. User data script errors
4. IAM permission issues

**Solutions:**

1. **Check Instance Status**
   ```
   - Navigate to EC2 → Instances
   - Check Status Checks tab
   - Review Instance Status and System Status
   - Check event log for errors
   ```

2. **Verify AMI**
   ```
   - Confirm AMI ID is valid
   - Check AMI is available in region
   - Verify AMI compatibility with instance type
   ```

3. **Review User Data Script**
   ```
   - Check /var/log/cloud-init-output.log via Console
   - Look for script errors
   - Test script manually
   - Fix syntax errors
   ```

4. **Check IAM Permissions**
   ```
   - Verify instance role exists
   - Check role has SSM permissions
   - Review role trust policy
   ```

### Issue: Cannot Connect via Session Manager

**Symptoms:**
- "Session Manager unavailable" error
- Connection timeout
- "No managed instances" error

**Possible Causes:**
1. Instance not registered with SSM
2. IAM role missing or incorrect
3. SSM Agent not installed
4. Network connectivity issues

**Solutions:**

1. **Check SSM Agent Status**
   ```
   - Connect via EC2 Console → Instance → Connect → Session Manager
   - Check if SSM Agent is running
   - Review SSM Agent logs: /var/log/amazon/ssm/
   ```

2. **Verify IAM Role**
   ```
   - Confirm instance has IAM role attached
   - Check role includes AmazonSSMManagedInstanceCore policy
   - Verify role trust policy allows EC2 service
   ```

3. **Check Network Connectivity**
   ```
   - Verify instance can reach SSM endpoints
   - Check VPC endpoints for SSM (if using)
   - Review security group egress rules
   ```

4. **Restart SSM Agent**
   ```
   - If possible, restart agent:
   sudo systemctl restart amazon-ssm-agent
   ```

---

## Load Balancer Issues

### Issue: ALB Returns 502 Bad Gateway

**Symptoms:**
- 502 errors when accessing application
- Intermittent failures

**Possible Causes:**
1. Target not responding
2. Target health check failing
3. Target closing connections
4. Application errors

**Solutions:**

1. **Check Target Health**
   ```
   - Navigate to Target Groups → Targets
   - Verify targets are healthy
   - Check for unhealthy targets
   ```

2. **Review Application Logs**
   ```
   - Connect to EC2 instance via Session Manager
   - Check NGINX logs: /var/log/nginx/
   - Look for application errors
   ```

3. **Test Target Directly**
   ```
   - From EC2 instance: curl localhost
   - Check if application responds locally
   - Verify application is listening on correct port
   ```

4. **Check Idle Timeout**
   ```
   - Review ALB idle timeout setting
   - Increase if application is slow
   - Default is 60 seconds
   ```

### Issue: Uneven Traffic Distribution

**Symptoms:**
- One instance receiving more traffic
- Uneven load on targets

**Possible Causes:**
1. Round-robin not working
2. Sticky sessions enabled
3. Cross-zone load balancing disabled
4. Instance capacity differences

**Solutions:**

1. **Check Load Balancing Algorithm**
   ```
   - ALB uses round-robin by default
   - Verify cross-zone load balancing is enabled
   - Check target weights (if using weighted routing)
   ```

2. **Review Sticky Sessions**
   ```
   - Check if sticky sessions are enabled
   - Consider disabling for better distribution
   - If needed, use application-level session handling
   ```

3. **Enable Cross-Zone Load Balancing**
   ```
   - ALB → Attributes → Cross-zone load balancing
   - Set to enabled
   - This distributes traffic across all AZs
   ```

---

## Auto Scaling Issues

### Issue: Instances Not Scaling Up

**Symptoms:**
- High CPU but no new instances
- Capacity stuck at minimum

**Possible Causes:**
1. Scaling policy not configured
2. Scaling cooldown not reached
3. Resource limits reached
4. Metric not configured correctly

**Solutions:**

1. **Check Scaling Policy**
   ```
   - Navigate to Auto Scaling Groups
   - Verify scaling policy exists
   - Check target tracking configuration
   - Review CPU threshold (default 60%)
   ```

2. **Review Scaling Activities**
   ```
   - Check Activity tab in Auto Scaling Group
   - Look for failed scaling activities
   - Review error messages
   ```

3. **Check Service Quotas**
   ```
   - Verify EC2 instance limits in region
   - Check if maximum group size reached
   - Review service quotas in AWS Console
   ```

4. **Test Scaling Manually**
   ```
   - Use "Set desired capacity" to test
   - Increase capacity manually
   - Verify instances launch successfully
   ```

### Issue: Instances Scaling Down Too Fast

**Symptoms:**
- Instances terminating during traffic spikes
- Frequent scaling in/out

**Possible Causes:**
1. Cooldown period too short
2. Scaling threshold too aggressive
3. Metric noise causing false positives

**Solutions:**

1. **Adjust Cooldown Period**
   ```
   - Increase scale-in cooldown
   - Default is 300 seconds
   - Set to 600-900 seconds for stability
   ```

2. **Review Scaling Threshold**
   ```
   - Lower target threshold (e.g., 40% instead of 60%)
   - This provides buffer before scaling in
   - Monitor for optimal setting
   ```

3. **Use Instance Protection**
   ```
   - Enable instance protection for critical instances
   - Prevents scale-in during important operations
   ```

---

## Database Issues

### Issue: Cannot Connect to RDS

**Symptoms:**
- Application database connection errors
- Timeout connecting to database
- "Access denied" errors

**Possible Causes:**
1. Security group blocking access
2. Database not accessible from VPC
3. Incorrect credentials
4. Database not ready

**Solutions:**

1. **Check Security Groups**
   ```
   - Verify RDS security group allows EC2 security group
   - Check port (3306 for MySQL, 5432 for PostgreSQL)
   - Confirm security group is attached to RDS
   ```

2. **Verify Database Status**
   ```
   - Navigate to RDS → Databases
   - Check database is "Available"
   - Review endpoint configuration
   - Check for maintenance events
   ```

3. **Test Connection**
   ```
   - From EC2 instance: mysql -h <endpoint> -u <user> -p
   - Verify credentials are correct
   - Check if DNS resolves endpoint
   ```

4. **Review VPC Configuration**
   ```
   - Verify RDS is in correct VPC
   - Check subnet group configuration
   - Verify route tables
   ```

### Issue: Database Performance Slow

**Symptoms:**
- Slow queries
- High CPU on RDS
- Connection timeouts

**Possible Causes:**
1. Insufficient resources
2. Unoptimized queries
3. High connection count
4. Storage I/O limits

**Solutions:**

1. **Check CloudWatch Metrics**
   ```
   - Review CPUUtilization metric
   - Check FreeableMemory
   - Monitor DatabaseConnections
   - Review ReadLatency and WriteLatency
   ```

2. **Enable Enhanced Monitoring**
   ```
   - Navigate to RDS → Modify
   - Enable Enhanced Monitoring
   - Set granularity to 60 seconds
   - Review process-level metrics
   ```

3. **Review Query Performance**
   ```
   - Enable Performance Insights
   - Review top SQL statements
   - Identify slow queries
   - Optimize indexes
   ```

4. **Scale Resources**
   ```
   - Consider upgrading instance class
   - Increase allocated storage
   - Use Provisioned IOPS if needed
   - Enable Multi-AZ for failover
   ```

---

## Security Issues

### Issue: WAF Blocking Legitimate Traffic

**Symptoms:**
- Legitimate users blocked
- WAF high block rate
- False positives

**Possible Causes:**
1. WAF rules too aggressive
2. Rate limiting too strict
3. IP block rules incorrect

**Solutions:**

1. **Review WAF Logs**
   ```
   - Enable WAF logging to S3
   - Analyze blocked requests
   - Identify false positives
   ```

2. **Adjust WAF Rules**
   ```
   - Count mode before blocking
   - Tune rule thresholds
   - Exclude known good IPs
   ```

3. **Implement Allow Lists**
   ```
   - Create IP set for known good IPs
   - Add allow rule before block rules
   - Regularly review and update
   ```

### Issue: SSL Certificate Issues

**Symptoms:**
- Certificate errors in browser
- HTTPS not working
- Certificate expired

**Possible Causes:**
1. Certificate not valid for domain
2. Certificate expired
3. Chain incomplete
4. Not attached to ALB

**Solutions:**

1. **Check Certificate Status**
   ```
   - Navigate to ACM
   - Verify certificate is valid
   - Check expiration date
   - Review domain validation status
   ```

2. **Verify Certificate Attachment**
   ```
   - Navigate to ALB → Listeners
   - Check port 443 listener
   - Verify certificate is selected
   - Replace if needed
   ```

3. **Renew Certificate**
   ```
   - ACM auto-renews if validation works
   - Check DNS validation records
   - Or re-import certificate if using third-party
   ```

---

## Performance Issues

### Issue: Slow Application Response

**Symptoms:**
- High latency
- Slow page loads
- Poor user experience

**Possible Causes:**
1. Application bottlenecks
2. Database performance
3. Network latency
4. CDN misconfiguration

**Solutions:**

1. **Identify Bottleneck**
   ```
   - Check CloudWatch metrics
   - Review ALB target response time
   - Check database latency
   - Monitor EC2 CPU
   ```

2. **Optimize Database**
   ```
   - Add indexes to slow queries
   - Enable query cache
   - Consider read replicas
   - Implement connection pooling
   ```

3. **Improve Caching**
   ```
   - Verify CloudFront is caching
   - Check cache hit ratio
   - Adjust cache behaviors
   - Cache static assets
   ```

4. **Scale Resources**
   ```
   - Increase Auto Scaling maximum
   - Upgrade instance types
   - Scale database instance
   - Add more AZs
   ```

---

## CloudFront Issues

### Issue: CloudFront Not Caching

**Symptoms:**
- Cache hit ratio near 0%
- High origin requests
- No performance improvement

**Possible Causes:**
1. Cache behavior misconfiguration
2. Origin sends no-cache headers
3. Cache key configuration
4. TTL settings too low

**Solutions:**

1. **Check Cache Behavior**
   ```
   - Navigate to CloudFront → Behaviors
   - Verify cache is enabled
   - Check allowed HTTP methods
   - Review forwarded cookies/headers
   ```

2. **Review Origin Headers**
   ```
   - Check application response headers
   - Remove Cache-Control: no-cache
   - Set appropriate TTL
   - Use Cache-Control: public, max-age=3600
   ```

3. **Adjust TTL Settings**
   ```
   - Increase default TTL
   - Set minimum TTL appropriately
   - Configure maximum TTL
   - Default: 86400 seconds (24 hours)
   ```

4. **Verify Cache Key**
   ```
   - Review forwarded cookies/headers
   - Minimize unique cache keys
   - Use whitelisted headers instead of all
   ```

---

## Monitoring Issues

### Issue: CloudWatch Alarms Not Firing

**Symptoms:**
- Alarms in OK state despite issues
- No notifications received
- Metrics not updating

**Possible Causes:**
1. Alarm threshold incorrect
2. Metric not being collected
3. SNS topic misconfigured
4. Evaluation period too long

**Solutions:**

1. **Verify Alarm Configuration**
   ```
   - Check alarm threshold settings
   - Review evaluation periods
   - Test with known bad values
   ```

2. **Check Metric Collection**
   ```
   - Verify metric exists in CloudWatch
   - Check metric data points
   - Confirm metric namespace
   ```

3. **Test SNS Topic**
   ```
   - Navigate to SNS → Topics
   - Test publish to topic
   - Verify subscription is confirmed
   - Check endpoint is valid
   ```

4. **Review Alarm History**
   ```
   - Check alarm state transitions
   - Review alarm evaluation logs
   - Look for configuration changes
   ```

---

## Getting Help

### AWS Support
- **AWS Console**: Support Center
- **Documentation**: AWS Documentation
- **Forums**: AWS Discussion Forums

### Internal Resources
- **Team**: contact your DevOps team
- **Documentation**: Review internal docs
- **Runbooks**: Check operational runbooks

### Useful Commands

```bash
# Check EC2 instance status
aws ec2 describe-instance-status --instance-ids i-1234567890abcdef0

# Describe Auto Scaling activities
aws autoscaling describe-scaling-activities --auto-scaling-group-name web-app-asg

# Check ALB target health
aws elbv2 describe-target-health --target-group-arn arn:aws:elasticloadbalancing:region:account:targetgroup/name/id

# View RDS metrics
aws cloudwatch get-metric-statistics --namespace AWS/RDS --metric-name CPUUtilization --dimensions Name=DBInstanceIdentifier,Value=db-name --start-time 2024-01-01T00:00:00Z --end-time 2024-01-01T23:59:59Z --period 3600 --statistics Average

# Test connectivity from EC2
curl -I https://www.google.com
```

---

## Prevention

### Best Practices
1. Monitor proactively, not reactively
2. Test disaster recovery procedures
3. Keep documentation updated
4. Conduct regular health checks
5. Use infrastructure as code
6. Implement automated testing
7. Maintain backups
8. Review logs regularly

### Regular Maintenance
- Weekly: Review CloudWatch dashboards
- Monthly: Check security groups and IAM policies
- Quarterly: Review and update alarm thresholds
- Annually: Conduct full architecture review

---

## References

- AWS Troubleshooting: https://docs.aws.amazon.com/troubleshooting/
- Service Health Dashboard: https://status.aws.amazon.com/
- Personal Health Dashboard: https://phd.aws.amazon.com/
