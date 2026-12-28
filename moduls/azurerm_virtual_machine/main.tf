resource "azurerm_network_interface" "nic" {
    for_each = var.vms
  name                = each.value.nic_name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = data.azurerm_subnet.subnet[each.key].id
    private_ip_address_allocation = "Dynamic"
  }
}




resource "azurerm_virtual_machine" "vm" {
    for_each = var.vms 
  name                  = each.value.virtual_machine_name
  location              = each.value.location
  resource_group_name   = each.value.resource_group_name
  network_interface_ids = [azurerm_network_interface.nic[each.key].id]
  vm_size               = each.value.vm_size
  os_profile {
  computer_name = each.value.virtual_machine_name
  admin_username = each.value.admin_username
  admin_password = data.azurerm_key_vault_secret.admin_password[each.key].value
}

os_profile_linux_config {
  disable_password_authentication = false
}

storage_os_disk {
  name              = "${each.value.virtual_machine_name}-osdisk"
  caching           = "ReadWrite"
  create_option     = "FromImage"
  managed_disk_type = "Standard_LRS"
}
 
  storage_image_reference {
    publisher = each.value.image_publisher
    offer     = each.value.image_offer
    sku       = each.value.sku
    version   = each.value.image_version
  }
 
 
 
}