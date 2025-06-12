# Azure VPN Gateway with Point-to-Site (P2S) Configuration

Azure VPN GatewayのPoint-to-Site (P2S) 構成をAzure Verified Modules (AVM) のBicepテンプレートを使用して作成します。

![](image.png)

## アーキテクチャ概要

```
Internet
    |
    v
[VPN Client] (Certificate Authentication)
    |
    v
[VPN Gateway] (Public IP) - P2S Connection
    |
    v
[Virtual Network] (10.255.0.0/16)
    |-- Subnet: GatewaySubnet (10.255.255.0/26)
```

### 構成要素

- **Virtual Network**: メインのネットワーク (10.255.0.0/16)
  - GatewaySubnet (10.255.255.0/26) - VPN Gateway専用サブネット
- **VPN Gateway**: Point-to-Site VPN接続を提供

### Point-to-Site (P2S) 構成

- **認証方式**: 証明書認証
- **VPNプロトコル**: SSTP, IkeV2
- **クライアントアドレスプール**: 172.16.0.0/24
- **VPN Gateway SKU**: VpnGw2 (カスタマイズ可能)

## 前提条件

1. Azure CLI がインストールされていること
2. Bicep CLI がインストールされていること
3. Azureサブスクリプションへの適切な権限があること
4. P2S認証用のルート証明書が準備されていること

### インストール手順

```bash
# Azure CLI のインストール (macOS)
brew install azure-cli

# Bicep CLI のインストール
az bicep install
```

## 証明書の準備

Point-to-Site VPN接続には証明書認証が必要です。以下の手順で証明書を準備してください。

```bash
$ script/generate-certificates
```

## デプロイ方法

### デプロイの実行

```bash
$ script/deploy
```

### 手動デプロイ

```bash
# 証明書データを環境変数に設定
CERT_DATA="YOUR_BASE64_CERTIFICATE_DATA_HERE"

# Resource Group 作成
az group create --name rg

# テンプレートの検証
az deployment group validate \
    --resource-group rg \
    --template-file main.bicep \
    --parameters main.bicepparam \
    --parameters rootCertificateData="$CERT_DATA"

# デプロイの実行
az deployment group create \
    --name "vpn-gateway-deployment-$(date +%Y%m%d-%H%M%S)" \
    --resource-group rg \
    --template-file main.bicep \
    --parameters main.bicepparam \
    --parameters rootCertificateData="$CERT_DATA"
```

## 使用しているAzure Verified Modules

このプロジェクトでは以下のAzure Verified Modules (AVM) を使用しています：

- `avm/res/network/virtual-network:0.6.1` - Virtual Network
- `avm/res/network/network-security-group:0.2.0` - Network Security Group
- `avm/res/network/virtual-network-gateway:0.6.1` - VPN Gateway

## VPNクライアントの設定

### 1. VPN構成ファイルのダウンロード

デプロイ完了後、Azure PortalからVPN構成ファイルをダウンロードします：

1. Azure Portal > VPN Gateway > Point-to-site configuration
2. "Download VPN client" をクリック
3. 適切なプラットフォーム用の構成ファイルをダウンロード

### 2. クライアント証明書のインストール

作成したクライアント証明書（P2SChildCert）をクライアントマシンにインストールします。

### 3. VPN接続の確立

ダウンロードした構成ファイルを使用してVPN接続を確立します。

## セキュリティ考慮事項

### Network Security Group ルール

- **VirtualNetwork**: VNet内通信を許可
- **AzureLoadBalancer**: Azure Load Balancerからの通信を許可

### 証明書管理

- ルート証明書は安全に保管してください
- クライアント証明書の有効期限を定期的に確認してください
- 必要に応じて証明書の失効リストを管理してください

## コスト

### VPN Gateway

- **VpnGw1**: 約$140/月
- **VpnGw2**: 約$350/月
- **VpnGw3**: 約$1,200/月
- **データ転送**: 送信データに対して課金

### その他のリソース

- **Public IP**: 約$3.5/月
- **Virtual Network**: 無料
- **Network Security Group**: 無料

## トラブルシューティング

### よくある問題

1. **デプロイエラー**: リソース名の重複
   - 解決策: `main.bicepparam`でユニークな名前を設定

2. **VPN Gateway作成失敗**: GatewaySubnetサイズ不足
   - 解決策: GatewaySubnetを/27以上に設定（推奨は/24）

3. **P2S接続失敗**: 証明書の問題
   - 解決策: 証明書チェーンとクライアント証明書を確認

### ログの確認

```bash
# デプロイメントログの確認
az deployment sub show --name "deployment-name" --query properties.error

# VPN Gatewayの状態確認
az network vnet-gateway show --name "vpngw-name" --resource-group "rg-name"

# P2S接続の確認
az network vnet-gateway list-vpn-connections --name "vpngw-name" --resource-group "rg-name"
```

## 管理とメンテナンス

### 証明書の更新

```bash
# 新しいルート証明書の追加
az network vnet-gateway root-cert create \
    --gateway-name "vpngw-name" \
    --resource-group "rg-name" \
    --name "NewRootCert" \
    --public-cert-data "BASE64_CERT_DATA"

# 古い証明書の削除
az network vnet-gateway root-cert delete \
    --gateway-name "vpngw-name" \
    --resource-group "rg-name" \
    --name "OldRootCert"
```

### 監視

Azure Monitorを使用してVPN Gateway の接続状況とパフォーマンスを監視できます：

- 接続数
- 帯域幅使用量
- パケット数
- 接続の健全性

## クリーンアップ

リソースを削除するには：

```bash
az group delete --name "rg" --yes --no-wait
```

## カスタマイズ

### 高可用性構成

Zone-redundant SKU（VpnGw1AZ, VpnGw2AZ, VpnGw3AZ）を使用することで、可用性ゾーン間での冗長性を確保できます。

### AAD認証

証明書認証の代わりにAzure Active Directory認証を使用することも可能です。

### 複数サイト接続

Site-to-Site VPN接続と組み合わせることで、複数のオンプレミスサイトとの接続も可能です。

## 貢献

このプロジェクトへの貢献を歓迎します。プルリクエストを送信する前に、以下を確認してください：

1. Bicepテンプレートの構文チェック
2. セキュリティベストプラクティスの遵守
3. ドキュメントの更新

## ライセンス

このプロジェクトはMITライセンスの下で公開されています。
