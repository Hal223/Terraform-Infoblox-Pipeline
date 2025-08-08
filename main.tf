# ./main.tf

# This variable will be populated by the pipeline via the generated .tfvars.json file
variable "allocated_vnets" {
  description = "VNets dynamically allocated by the IPAM pipeline."
  type = map(object({
    name_prefix          = string
    eastus_address_space = string
    centralus_address_space = string
  }))
  default = {} # Defaults to empty if no new VNets are requested
}

# --- DYNAMIC VNets managed by the IPAM Pipeline ---
# This block only creates VNets if the 'allocated_vnets' variable has entries.
module "new_ipam_vnets" {
  for_each = var.allocated_vnets # Loop over VNets requested in the PR
  source   = "./modules/vnet-regional-pair"

  vnet_name_prefix = each.value.name_prefix
  
  resource_group_names = module.networking_rg.names # Assumes one RG pair for all

  address_spaces = {
    "eastus"    = each.value.eastus_address_space
    "centralus" = each.value.centralus_address_space
  }

  tags = {
    IPAM = "Infoblox-Managed"
  }
}


# --- STATIC VNets with pre-allocated networks ---
# This VNet is defined statically. The pipeline will NOT request an IP for it.
module "existing_legacy_vnet" {
  source = "./modules/vnet-regional-pair"

  vnet_name_prefix = "legacy-vnet"

  resource_group_names = module.networking_rg.names

  # The address spaces are hard-coded and not managed by the pipeline
  address_spaces = {
    "eastus"    = "10.100.0.0/16"
    "centralus" = "10.101.0.0/16"
  }
}