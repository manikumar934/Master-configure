output "vpc_id" {
  description = "ID of the lab VPC."
  value       = aws_vpc.lab.id
}

output "public_subnet_id" {
  description = "ID of the public subnet."
  value       = aws_subnet.public.id
}

output "jenkins_master_instance_id" {
  description = "EC2 instance ID of the Jenkins master."
  value       = aws_instance.master.id
}

output "jenkins_master_public_ip" {
  description = "Public IPv4 address of the Jenkins master."
  value       = aws_instance.master.public_ip
}

output "jenkins_master_private_ip" {
  description = "Private IPv4 address of the Jenkins master."
  value       = aws_instance.master.private_ip
}

output "jenkins_ui_url" {
  description = "Jenkins UI URL restricted by security group to admin_cidr."
  value       = "http://${aws_instance.master.public_ip}:8080"
}

output "build_agent_instance_id" {
  description = "EC2 instance ID of the build agent."
  value       = aws_instance.build_agent.id
}

output "build_agent_public_ip" {
  description = "Public IPv4 address used for outbound connectivity and ProxyJump."
  value       = aws_instance.build_agent.public_ip
}

output "build_agent_private_ip" {
  description = "Private IPv4 address used by Jenkins for agent SSH."
  value       = aws_instance.build_agent.private_ip
}

output "deploy_agent_instance_id" {
  description = "EC2 instance ID of the deploy agent."
  value       = aws_instance.deploy_agent.id
}

output "deploy_agent_public_ip" {
  description = "Public IPv4 address used for outbound connectivity and ProxyJump."
  value       = aws_instance.deploy_agent.public_ip
}

output "deploy_agent_private_ip" {
  description = "Private IPv4 address used by Jenkins for agent SSH."
  value       = aws_instance.deploy_agent.private_ip
}

output "security_group_ids" {
  description = "Security group IDs for master, build agent, and deploy agent."
  value = {
    master       = aws_security_group.master.id
    build_agent  = aws_security_group.build_agent.id
    deploy_agent = aws_security_group.deploy_agent.id
  }
}
