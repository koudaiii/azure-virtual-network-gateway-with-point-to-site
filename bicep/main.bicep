// the scope, the deployment deploys resources to
targetScope = 'resourceGroup'

// parameters and default values
param tags object = {
  // Optional tags
  resourcegroup: 'pocpp'
  env: 'dev'
  github: 'pocpp/virtualnetworkgateway'
}
param timestamp string = utcNow('yyyyMMddHHmm')

// parameter using some resources
@secure()
param publicCertData string

module virtualNetwork 'br/public:avm/res/network/virtual-network:0.6.1' = {
  name: 'virtualNetworkDeployment'
  params: {
    // Required parameters
    addressPrefixes: [
      '10.10.0.0/16'
    ]
    name: 'vnet-${timestamp}'
    subnets: [
      {
        addressPrefix: '10.10.255.0/26'
        name: 'GatewaySubnet'
      }
    ]
    // Non-required parameters
    location: resourceGroup().location
    tags: tags // Optional tags
  }
}

module virtualNetworkGateway 'br/public:avm/res/network/virtual-network-gateway:0.6.1' = {
  name: 'virtualNetworkGatewayDeployment'
  params: {
    // Required parameters
    clusterSettings: {
      clusterMode: 'activePassiveNoBgp'
    }
    gatewayType: 'Vpn'
    name: 'vpn-${timestamp}'
    virtualNetworkResourceId: virtualNetwork.outputs.resourceId
    location: resourceGroup().location
    skuName: 'VpnGw2AZ'
    vpnGatewayGeneration: 'Generation2'
    vpnType: 'RouteBased'
    clientRootCertData: publicCertData
    vpnClientAddressPoolPrefix: '172.16.202.0/24'
    tags: tags // Optional tags
  }
}

module dnsResolver 'br/public:avm/res/network/dns-resolver:0.5.3' = {
  name: 'dnsResolverDeployment'
  params: {
    // Required parameters
    name: 'dr-${timestamp}'
    virtualNetworkResourceId: virtualNetwork.outputs.resourceId
    // code: 'InternalServerError'
    // message: 'Operation has exceeded maximum processing count. inboundEndpointResourceId=/subscriptions/0bf5bc92-8ea2-4160-a704-7130857f3ba3/resourceGroups/sqldemo/dnsResolvers/dr-202505111511/inboundEndpoints/dnsInboundEndpoint, circuitBreaker=[state=Open, processedCount=6, maxProcessedCount=5]'
    // inboundEndpoints: [
    //   {
    //     name: 'drie-${timestamp}'
    //     subnetResourceId: '${virtualNetwork.outputs.resourceId}/subnets/dnsSubnet'
    //     location: resourceGroup().location
    //     privateIpAllocationMethod: 'Dynamic'
    //     tags: tags // Optional tags
    //   }
    // ]
    location: resourceGroup().location
    tags: tags // Optional tags
  }
}
