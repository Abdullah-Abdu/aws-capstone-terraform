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



# Creating Bastion Host
resource "aws_instance" "webserver" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = var.aws_instance_type_t3micro
  availability_zone      = var.aws_availability_zone_a
  vpc_security_group_ids = [aws_security_group.aws_ssh_sg.id,aws_security_group.aws_webserver_sg.id]
  subnet_id              = aws_subnet.public_subnet_1.id
  #user_data              = file("bastion-userdata.sh")
  key_name               = "vockey" # Create new key if using different region than us-west-2
  user_data              = templatefile("${path.module}/userdata3.sh", {
    rds_endpoint = aws_db_instance.mysql.endpoint
    db_username1  = var.db_username1
    db_password1 = var.db_password1
    db_name1      = var.db_name1})
  tags = {
    Name = "AwsCapstonewebser"
  }
}

# Creating Bastion Host
/* resource "aws_instance" "webserver4" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = var.aws_instance_type_t3micro
  availability_zone      = var.aws_availability_zone_a
  vpc_security_group_ids = [aws_security_group.aws_ssh_sg.id,aws_security_group.aws_webserver_sg.id]
  subnet_id              = aws_subnet.public_subnet_1.id
  key_name               = "vockey" # Create new key if using different region than us-west-2
  user_data              = templatefile("${path.module}/userdata.sh", {
    rds_endpoint = aws_db_instance.mysql.endpoint
    db_username1 = var.db_username1
    db_password1 = var.db_password1
    db_name1 = var.db_name1})
  tags = {
    Name = "AwsCapstonewebser4"
  }
} */
