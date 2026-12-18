resource "aws_ecr_repository" "main" {

  count = 3
  name = var.ecr_repository_name[count.index]

  image_scanning_configuration {
    scan_on_push = true
  }
  encryption_configuration {
    encryption_type = "AES256"
  }

}