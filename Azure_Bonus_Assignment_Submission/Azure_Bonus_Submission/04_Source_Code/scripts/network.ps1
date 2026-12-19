$admin=(Invoke-RestMethod https://api.ipify.org).Trim()
if([ipaddress]::Parse($admin).AddressFamily -ne 'InterNetwork'){throw 'IPv4 required'}
if((az group exists -n $g) -ne 'false'){throw 'Existing group'}
az group create -n $g -l $l --tags $tags -o none
az network vnet create -g $g -n vnet-spin-wheel --address-prefixes 10.10.0.0/16 --subnet-name subnet-public --subnet-prefixes 10.10.1.0/24 --tags $tags -o none
az network vnet subnet create -g $g --vnet-name vnet-spin-wheel -n subnet-private --address-prefixes 10.10.2.0/24 --default-outbound-access false -o none
az network nsg create -g $g -n nsg-spin-wheel --tags $tags -o none
foreach($rule in @(@('SSH',100,"$admin/32",22,'Allow','Tcp'),@('Web',110,'Internet',80,'Allow','Tcp'),@('BlockOthers',120,'*','*','Deny','*'))){
 az network nsg rule create -g $g --nsg-name nsg-spin-wheel -n $rule[0] --priority $rule[1] --source-address-prefixes $rule[2] --destination-port-ranges $rule[3] --access $rule[4] --protocol $rule[5] --direction Inbound -o none
}
az network public-ip create -g $g -n pip-spin-wheel --sku Standard --allocation-method Static --tags $tags -o none
az network nic create -g $g -n nic-spin-wheel --vnet-name vnet-spin-wheel --subnet subnet-public --network-security-group nsg-spin-wheel --public-ip-address pip-spin-wheel --tags $tags -o none
