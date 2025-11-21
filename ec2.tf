# Get the latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]   # REQUIRED FIX

  filter {
    name   = "name"
    values = ["al2023-ami-*-kernel-6.1-x86_64"]
    #values = ["al2023-ami-*-x86_64"]
  }
}

/* # Creating Bastion Host
resource "aws_instance" "bastion" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = var.aws_instance_type_t3micro
  availability_zone      = var.aws_availability_zone_a
  vpc_security_group_ids = [aws_security_group.aws_ssh_sg.id,aws_security_group.aws_webserver_sg.id]
  subnet_id              = aws_subnet.public_subnet_1.id
  key_name               = "vockey" # Create new key if using different region than us-west-2
  #user_data              = file("bastion-userdata.sh")
  tags = {
    Name = "AwsCapstoneBastionHost"
  }
} */

/* # Creating Bastion Host
resource "aws_instance" "bastion1" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = var.aws_instance_type_t3micro
  availability_zone      = var.aws_availability_zone_a
  vpc_security_group_ids = [aws_security_group.aws_ssh_sg.id,aws_security_group.aws_webserver_sg.id]
  subnet_id              = aws_subnet.public_subnet_1.id
  key_name               = "vockey" # Create new key if using different region than us-west-2
  user_data = templatefile("${path.module}/bastion-userdata.sh", {rds_endpoint = aws_db_instance.mysql.endpoint})
  tags = {
    Name = "AwsCapstoneBastionHost1"
  }
} */

# Creating Bastion Host
resource "aws_instance" "webserver" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = var.aws_instance_type_t3micro
  availability_zone      = var.aws_availability_zone_a
  vpc_security_group_ids = [aws_security_group.aws_ssh_sg.id,aws_security_group.aws_webserver_sg.id]
  subnet_id              = aws_subnet.public_subnet_1.id
  #user_data              = file("bastion-userdata.sh")
  key_name               = "vockey" # Create new key if using different region than us-west-2
  user_data              = templatefile("${path.module}/bastion-userdata.sh", {
    rds_endpoint = aws_db_instance.mysql.endpoint
    db_username  = var.db_username
    db_password  = var.db_password
    db_name      = var.db_name})
  tags = {
    Name = "AwsCapstonewebser"
  }
}
# Commenting out the Web Server Instances 
# These instances are not required, since we are using Auto Scaling Group

# # Create Web Server Instance in Public Subnet 1
# resource "aws_instance" "web" {
#   ami                    = data.aws_ami.amazon_linux_2.id
#   instance_type          = var.aws_instance_type_t3micro
#   availability_zone      = var.aws_availability_zone_a
#   vpc_security_group_ids = [aws_security_group.aws_ssh_sg.id, aws_security_group.aws_webserver_sg.id]
#   subnet_id              = aws_subnet.public_subnet_1.id
#   key_name               = "vockey" # Create new key if using different region than us-west-2
#   user_data              = file("loadbalancertest.sh")
#   tags = {
#     Name = "AwsCapstoneWebServer"
#   }
# }

# # Second Instance for Load Balancing testing -- Will be replaced by Auto Scaling Group
# resource "aws_instance" "web2" {
#   ami                    = data.aws_ami.amazon_linux_2.id
#   instance_type          = var.aws_instance_type_t2micro
#   availability_zone      = var.aws_availability_zone_b
#   vpc_security_group_ids = [aws_security_group.aws_ssh_sg.id, aws_security_group.aws_webserver_sg.id]
#   subnet_id              = aws_subnet.public_subnet_2.id
#   key_name               = "vockey" # Create new key if using different region than us-west-2
#   user_data              = file("loadbalancertest.sh")
#   tags = {
#     Name = "AwsCapstoneWebServer2"
#   }
# }