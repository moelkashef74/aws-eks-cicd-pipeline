output "jenkins_ec2_ip" {
  value = aws_instance.jenkins.public_ip
}
