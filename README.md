# Solana NFT Print Server

一个基于Express.js的Solana NFT打印服务器，用于从Master NFT创建新的Edition NFT。

## 功能特性

- 🎨 从Master NFT打印新的Edition NFT
- 🔐 支持私钥钱包身份验证
- 🚀 基于Metaplex Token Metadata标准
- 📡 RESTful API接口
- ⚡ 快速部署和配置

## 环境要求

- Node.js 16+
- npm 或 yarn
- Solana钱包私钥文件 (`nftPriv.json`)

## 快速开始

### 1. 安装依赖

```bash
npm install
```

### 2. 配置钱包

在项目根目录创建 `nftPriv.json` 文件，包含你的Solana钱包私钥：

```json
[123,45,67,89,...] // 你的私钥数组
```

### 3. 启动服务器

```bash
npm start
```

服务器将在 `http://localhost:3000` 启动。

## API 接口

### POST /print

打印新的NFT Edition

**请求参数：**
```json
{
  "userAddress": "用户钱包地址",
  "masterMint": "Master NFT的Mint地址"
}
```

**响应示例：**
```json
{
  "success": true,
  "editionMint": "新创建的Edition Mint地址"
}
```

### GET /health

健康检查接口

**响应示例：**
```json
{
  "status": "healthy",
  "timestamp": "2024-01-01T00:00:00.000Z",
  "service": "solana-print-server"
}
```

## 部署指南

### 本地开发部署

1. **克隆项目**
```bash
git clone <repository-url>
cd solana-print-server
```

2. **安装依赖**
```bash
npm install
```

3. **配置环境**
   - 确保 `nftPriv.json` 文件存在且包含有效的私钥
   - 检查 `server.js` 中的RPC端点配置

4. **启动服务**
```bash
node server.js
```

### 生产环境部署

#### 使用 PM2 部署

1. **安装 PM2**
```bash
npm install -g pm2
```

2. **启动应用**
```bash
npm run pm2:start
```

3. **管理应用**
```bash
npm run pm2:stop    # 停止应用
npm run pm2:restart # 重启应用
npm run pm2:logs    # 查看日志
```

#### 使用 Docker 部署

1. **构建和运行**
```bash
npm run docker:build
npm run docker:run
```

2. **使用 Docker Compose**
```bash
npm run docker:compose
```

#### 使用部署脚本

```bash
# PM2 部署
./deploy.sh pm2

# Docker 部署
./deploy.sh docker

# Docker Compose 部署
./deploy.sh docker-compose

# Vercel 部署
./deploy.sh vercel
```

### 云服务部署

#### Vercel 部署

1. **安装 Vercel CLI**
```bash
npm i -g vercel
```

2. **部署**
```bash
vercel --prod
```

#### Railway 部署

1. **连接 GitHub 仓库**
2. **设置环境变量**
3. **自动部署**

## 环境变量配置

复制 `env.example` 为 `.env` 并配置：

```env
PORT=3000
SOLANA_RPC_URL=https://api.devnet.solana.com
NODE_ENV=production
```

## 安全注意事项

- 🔒 确保 `nftPriv.json` 文件权限设置为 600
- 🚫 不要将私钥文件提交到版本控制系统
- 🔐 在生产环境中使用环境变量管理敏感信息
- 🛡️ 配置防火墙规则限制访问
- 📝 定期更新依赖包

## 监控和日志

### 使用 PM2 监控
```bash
pm2 monit
pm2 logs solana-print-server
```

### 日志配置
在 `server.js` 中添加日志中间件：
```javascript
import morgan from 'morgan';
app.use(morgan('combined'));
```

## 故障排除

### 常见问题

1. **私钥文件错误**
   - 确保 `nftPriv.json` 格式正确
   - 检查文件路径和权限

2. **RPC 连接失败**
   - 检查网络连接
   - 尝试不同的 RPC 端点

3. **交易失败**
   - 确保钱包有足够的 SOL
   - 检查 Master NFT 状态

### 调试模式
```bash
DEBUG=* node server.js
```

## 贡献指南

1. Fork 项目
2. 创建功能分支
3. 提交更改
4. 推送到分支
5. 创建 Pull Request

## 许可证

ISC License

## 支持

如有问题，请提交 Issue 或联系维护者。