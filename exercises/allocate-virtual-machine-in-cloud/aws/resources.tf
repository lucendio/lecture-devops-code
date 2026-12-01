resource "aws_key_pair" "ssh" {
  public_key = file(var.sshPublicKeyPath)
}


resource "aws_instance" "vm" {
  instance_type = "t2.nano"
  ami = data.aws_ami.image.id

  key_name = aws_key_pair.ssh.key_name

  associate_public_ip_address = true

  vpc_security_group_ids = [
    aws_security_group.main.id
  ]
}


resource "aws_security_group" "main" {
  name        = "main"
}

resource "aws_vpc_security_group_ingress_rule" "allow-ssh-inbound" {
  security_group_id = aws_security_group.main.id

  from_port = 22
  to_port = 22
  ip_protocol = "tcp"
  cidr_ipv4 = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "allow-http-inbound" {
  security_group_id = aws_security_group.main.id

  from_port = 8080
  to_port = 8080
  ip_protocol = "tcp"
  cidr_ipv4 = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "allow-all-outbound" {
  security_group_id = aws_security_group.main.id

  # NOTE: value means all protocol and entire port range
  ip_protocol = "-1"
  cidr_ipv4 = "0.0.0.0/0"
}
