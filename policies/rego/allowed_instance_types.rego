package terraform.policies.instances

allowed = {"t3.micro","t3.small","t3.medium","t3.large"}

deny[msg] {
  input.resource_type == "aws_instance"
  not allowed[input.instance_type]
  msg := sprintf("Tipo de instancia no permitido: %s", [input.instance_type])
}
