# Monitoring Guide

This document describes the monitoring and alerting strategy for the AWS Scalable Web Application.

## Monitoring Overview

The monitoring strategy follows the AWS Well-Architected Framework Operational Excellence Pillar, providing visibility into system health, performance, and security.

## Monitoring Components

### 1. Amazon CloudWatch

#### Metrics Collection
CloudWatch automatically collects metrics from all AWS services used in this architecture.

#### Key Metrics Monitored

##### EC2 Instance Metrics
- **CPUUtilization**: Percentage of allocated EC2 compute units
- **StatusCheckFailed**: Combined system and instance status checks
- **DiskReadOps** / **DiskWriteOps**: Disk operations
- **NetworkIn** / **NetworkOut**: Network traffic

##### ALB Metrics
- **RequestCount**: Number of requests processed
- **TargetResponseTime**: Time for ALB to receive response from targets
- **HTTPCode_Target_2XX** / **HTTPCode_Target_4XX** / **HTTPCode_Target_5XX**: HTTP response codes
- **HealthyHostCount** / **UnhealthyHostCount**: Target health status
- **SpilloverCount**: Requests rejected due to capacity limits

##### Auto Scaling Metrics
- **GroupMinSize**: Minimum group size
- **GroupMaxSize**: Maximum group size
- **GroupDesiredCapacity**: Desired capacity
- **GroupInServiceInstances**: Healthy instances in service
- **GroupPendingInstances**: Instances pending
- **GroupTerminatingInstances**: Instances terminating

##### RDS Metrics
- **CPUUtilization**: CPU usage percentage
- **FreeableMemory**: Available memory
- **FreeStorageSpace**: Available storage
- **DatabaseConnections**: Number of database connections
- **ReadLatency** / **WriteLatency**: Database operation latency
- **ReplicationLag**: Multi-AZ replication lag (should be near 0)

##### NAT Gateway Metrics
- **BytesInFromDestination** / **BytesOutToDestination**: Data transfer
- **ConnectionAttemptCount**: Connection attempts
- **ActiveConnectionCount**: Active connections

##### CloudFront Metrics
- **Requests**: Number of requests
- **BytesDownloaded**: Data delivered
- **4xxErrorRate** / **5xxErrorRate**: Error rates
- **OriginLatency**: Time for CloudFront to connect to origin

### 2. CloudWatch Dashboards

#### Main Dashboard: `web-app-dashboard`

**Widgets**:

1. **EC2 Overview**
   - Average CPU utilization across all instances
   - Instance count status
   - Network traffic graph

2. **ALB Performance**
   - Request count over time
   - Target response time
   - HTTP 4XX/5XX error rates
   - Healthy/unhealthy host counts

3. **Auto Scaling Status**
   - Current, minimum, maximum capacity
   - Scaling events timeline
   - Instance lifecycle states

4. **Database Health**
   - CPU and memory utilization
   - Free storage space
   - Database connections
   - Replication lag

5. **Network Metrics**
   - NAT Gateway data transfer
   - CloudFront request patterns
   - Cache hit ratios

6. **Security Events**
   - WAF blocked requests
   - Failed authentication attempts
   - Unusual traffic patterns

### 3. CloudWatch Alarms

#### Critical Alarms

##### EC2 High CPU
- **Name**: `web-app-ec2-high-cpu`
- **Metric**: `CPUUtilization`
- **Statistic**: Average
- **Period**: 5 minutes
- **Threshold**: > 80%
- **Evaluation Periods**: 3 consecutive
- **Action**: SNS notification

##### ALB High Error Rate
- **Name**: `web-app-alb-high-errors`
- **Metric**: `HTTPCode_Target_5XX_Count`
- **Statistic**: Sum
- **Period**: 1 minute
- **Threshold**: > 10% of requests
- **Evaluation Periods**: 2 consecutive
- **Action**: SNS notification + Auto Scaling trigger

##### RDS High CPU
- **Name**: `web-app-rds-high-cpu`
- **Metric**: `CPUUtilization`
- **Statistic**: Average
- **Period**: 5 minutes
- **Threshold**: > 80%
- **Evaluation Periods**: 3 consecutive
- **Action**: SNS notification

##### RDS Low Storage
- **Name**: `web-app-rds-low-storage`
- **Metric**: `FreeStorageSpace`
- **Statistic**: Average
- **Period**: 5 minutes
- **Threshold**: < 20% of total storage
- **Evaluation Periods**: 1 consecutive
- **Action**: SNS notification (urgent)

#### Warning Alarms

##### ALB Unhealthy Targets
- **Name**: `web-app-alb-unhealthy-targets`
- **Metric**: `UnhealthyHostCount`
- **Statistic**: Average
- **Period**: 1 minute
- **Threshold**: > 0
- **Evaluation Periods**: 2 consecutive
- **Action**: SNS notification

##### High Latency
- **Name**: `web-app-high-latency`
- **Metric**: `TargetResponseTime`
- **Statistic**: Average
- **Period**: 5 minutes
- **Threshold**: > 5 seconds
- **Evaluation Periods**: 3 consecutive
- **Action**: SNS notification

##### Scaling Activity
- **Name**: `web-app-scaling-activity`
- **Metric**: `GroupInServiceInstances`
- **Statistic**: Average
- **Period**: 5 minutes
- **Threshold**: Any change
- **Evaluation Periods**: 1 consecutive
- **Action**: SNS notification

#### Informational Alarms

##### Scheduled Events
- **Name**: `web-app-scheduled-events`
- **Metric**: EC2 scheduled events
- **Action**: SNS notification

##### Backup Status
- **Name**: `web-app-backup-status`
- **Metric**: RDS backup completion
- **Action**: SNS notification on failure

### 4. AWS CloudTrail

#### Logging Configuration
- **API Activity Logging**: All AWS API calls logged
- **Data Events**: S3 object-level logging (if applicable)
- **Log File Encryption**: Enabled with SSE-S3
- **Log Delivery**: S3 bucket with lifecycle policy
- **Cross-Region Logging**: Enabled for redundancy

#### Key Events Monitored
- Security group changes
- IAM role/ policy changes
- EC2 instance launches/terminations
- RDS modifications
- Auto Scaling configuration changes
- ALB/WAF rule modifications

### 5. VPC Flow Logs

#### Flow Log Configuration
- **Scope**: All VPC traffic
- **Traffic Type**: All (ACCEPT and REJECT)
- **Destination**: CloudWatch Logs
- **Retention**: 7 days (configurable)

#### Use Cases
- Network troubleshooting
- Security analysis
- Cost allocation
- Compliance auditing

### 6. Application Monitoring (Optional)

#### CloudWatch Agent
Install CloudWatch Agent on EC2 instances for additional metrics:

```json
{
  "metrics": {
    "metrics_collected": {
      "mem": {
        "measurement": ["mem_used_percent"]
      },
      "disk": {
        "measurement": ["disk_used_percent"]
      },
      "swap": {
        "measurement": ["swap_used_percent"]
      }
    },
    "append_dimensions": {
      "InstanceId": "${aws:InstanceId}"
    }
  }
}
```

#### Application Logs
Configure application logs to send to CloudWatch Logs:
- Nginx access logs
- Nginx error logs
- Application-specific logs

### 7. SNS Notifications

#### Topic Configuration
- **Topic Name**: `web-app-alerts`
- **Display Name**: `Web App Alerts`
- **Encryption**: Enabled (SSE)

#### Subscriptions
- **Email**: admin@example.com
- **SMS**: +1234567890
- **Lambda**: For automated remediation (optional)

#### Message Format
```
ALARM: web-app-ec2-high-cpu
Time: 2024-01-15 10:30:00 UTC
Metric: CPUUtilization
Threshold: > 80%
Current Value: 85.3%
Instance: i-1234567890abcdef0
Region: us-east-1
```

### 8. Custom Metrics

#### Application Performance Metrics
- Response time (from application logs)
- Error rate (from application logs)
- User activity (from application logs)
- Business metrics (custom)

#### Business Metrics
- Orders per minute
- Active users
- Revenue per hour
- Conversion rates

## Monitoring Best Practices

### 1. Metric Collection
- Use standard CloudWatch metrics where available
- Add custom metrics for business-critical data
- Set appropriate sampling intervals
- Use statistic combinations (avg, sum, min, max)

### 2. Alarm Thresholds
- Set thresholds based on baseline performance
- Avoid alarm fatigue with appropriate thresholds
- Use multiple evaluation periods for stability
- Differentiate between warning and critical alarms

### 3. Dashboard Design
- Group related metrics together
- Use consistent time ranges
- Include both current and historical data
- Make dashboards actionable

### 4. Alert Management
- Route alerts to appropriate teams
- Use different severity levels
- Include actionable information in alerts
- Implement on-call rotation

### 5. Log Management
- Set appropriate log retention periods
- Use log groups for organization
- Implement log rotation
- Encrypt sensitive log data

## Monitoring Procedures

### Daily Checks
1. Review CloudWatch dashboard for anomalies
2. Check alarm status
3. Review security events in CloudTrail
4. Verify backup completion

### Weekly Reviews
1. Analyze performance trends
2. Review alarm effectiveness
3. Check cost anomalies
4. Update thresholds if needed

### Monthly Assessments
1. Complete monitoring audit
2. Review and optimize metrics collection
3. Update dashboards
4. Conduct capacity planning

## Troubleshooting with Monitoring

### High CPU Usage
1. Check EC2 CPU utilization
2. Review Auto Scaling activity
3. Analyze application logs
4. Check for runaway processes

### High Error Rates
1. Review ALB 5XX errors
2. Check application logs
3. Verify database health
4. Check dependency availability

### Slow Performance
1. Review ALB target response time
2. Check database latency
3. Analyze network metrics
4. Review CloudFront cache hit ratio

### Scaling Issues
1. Check Auto Scaling metrics
2. Review launch template
3. Verify IAM permissions
4. Check resource limits

## Monitoring Tools

### AWS Native Tools
- CloudWatch Console
- AWS CLI
- CloudWatch API
- AWS SDKs

### Third-Party Tools (Optional)
- Datadog
- New Relic
- Splunk
- Grafana
- Prometheus

## References

- CloudWatch Documentation: https://docs.aws.amazon.com/cloudwatch/
- CloudTrail Documentation: https://docs.aws.amazon.com/cloudtrail/
- VPC Flow Logs: https://docs.aws.amazon.com/vpc/
