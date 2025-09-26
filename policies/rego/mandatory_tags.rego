package terraform.policies.tags

deny[msg] {
  input.resource_type == "aws_*"
  not input.tags.env
  msg := sprintf("Falta tag 'env' en %s", [input.name])
}

deny[msg] {
  input.resource_type == "aws_*"
  not input.tags.owner
  msg := sprintf("Falta tag 'owner' en %s", [input.name])
}
