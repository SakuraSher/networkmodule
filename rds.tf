resource "aws_kms_key" "kmskey" {
    count = var.env=="prod"?1:0
    deletion_window_in_days = 7

  
}

resource "aws_db_subnet_group" "rds" {
    name = "rds-group"
    subnet_ids =   module.network.private_subnet_ids
  
}

resource "random_password" "password" {
    length = 15
    special = false
    override_special = "asdfgjhkqwrtopASHLSGSAGNAX12345667890"
  
}

resource "aws_db_instance" "rds"{
    count =  "$var.env" == dev ? 1 : 0
    identifier = "${var.env}-${var.project}-rds"
    db_name = "mydb" #use var
    db_subnet_group_name = aws_db_subnet_groupd.rds.name
    vpc_security_group_ids = module.network.vpc_id
    engine = "postgres"
    engine_version = ""
    instance_class = "db.t3.micro"
    #how to add version of engine
    publicly_accessible = false
    backup_retention_period = 1
    allocated_storage = 20
    skip_final_snapshot = true
    apply_immediately = true
    username = "postgres"
    password = random_password.password.result


}

resource "aws_secretsmanager_secret" "dblink" {
  name = "${var.env}-${var.project}-rds-password"
  description = "database secret"
}

resource "aws_secretsmanager_secret_version" "dblink" {
    secret_id = aws_secretsmanager_secret.dblink.id
    secret_string = var.env==dev ? "${aws_db_instance}":0
  
}


