// Azure VPN Gateway with Point-to-Site (P2S) Configuration using Azure Verified Modules
targetScope = 'resourceGroup'

// Parameters
@description('The root certificate data for P2S authentication (Base64 encoded)')
@secure()
param rootCertificateData string

param timestamp string = utcNow('yyyyMMddHHmm')

// Variables
var tags = {
  ManagedBy: 'Bicep'
  Purpose: 'VPN-Gateway-P2S'
}

// Virtual Network Module (Azure Verified Module)
module virtualNetwork 'br/public:avm/res/network/virtual-network:0.6.1' = {
  name: 'vnet-vpn-deployment'
  params: {
    name: 'vnet-vpn-${timestamp}'
    location: resourceGroup().location
    tags: tags
    addressPrefixes: [
      '10.255.0.0/16'
    ]
    subnets: [
      {
        name: 'GatewaySubnet'
        addressPrefix: '10.255.255.0/26'
      }
    ]
  }
}

// VPN Gateway Module (Azure Verified Module)
module virtualNetworkGateway 'br/public:avm/res/network/virtual-network-gateway:0.6.1' = {
  name: 'virtualNetworkGatewayDeployment'
  params: {
    // Required parameters
    clusterSettings: {
      clusterMode: 'activePassiveNoBgp'
    }
    gatewayType: 'Vpn'
    name: 'vpn-gateway-${timestamp}'
    virtualNetworkResourceId: virtualNetwork.outputs.resourceId
    location: resourceGroup().location
    skuName: 'VpnGw2AZ'
    vpnGatewayGeneration: 'Generation2'
    vpnType: 'RouteBased'
    clientRootCertData: rootCertificateData
    vpnClientAddressPoolPrefix: '172.16.202.0/24'
    tags: tags // Optional tags
  }
}

// Outputs
output virtualNetworkId string = virtualNetwork.outputs.resourceId
output vpnGatewayId string = virtualNetworkGateway.outputs.resourceId
