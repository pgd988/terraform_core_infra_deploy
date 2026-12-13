output "app_vm_ip" {
  value = module.app_vm.external_ip
}

output "db_vm_ip" {
  value = module.db_vm.internal_ip
}

output "rmq_instance_group_id" {
  value = module.rmq_vm.instance_group_id
}
