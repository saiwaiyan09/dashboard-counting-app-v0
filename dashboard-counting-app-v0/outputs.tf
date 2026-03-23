output "dashboard_public_ip" {
  description = "Public IP to access Dashboard EC2 from your laptop"
  value       = aws_instance.dashboard_instance.public_ip
}

output "counting_private_ip" {
  description = "Private IP of Counting EC2"
  value       = aws_instance.counting_instance.private_ip
}