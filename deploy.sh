#!/bin/bash

# Solana Print Server 部署脚本
# 使用方法: ./deploy.sh [pm2|docker|vercel]

set -e

DEPLOY_METHOD=${1:-pm2}

echo "🚀 开始部署 Solana Print Server..."
echo "部署方式: $DEPLOY_METHOD"

# 检查必要文件
if [ ! -f "nftPriv.json" ]; then
    echo "❌ 错误: 未找到 nftPriv.json 文件"
    echo "请确保在项目根目录创建 nftPriv.json 文件"
    exit 1
fi

# 安装依赖
echo "📦 安装依赖..."
npm install

case $DEPLOY_METHOD in
    "pm2")
        echo "🔧 使用 PM2 部署..."
        
        # 检查 PM2 是否安装
        if ! command -v pm2 &> /dev/null; then
            echo "📥 安装 PM2..."
            npm install -g pm2
        fi
        
        # 停止现有进程
        pm2 stop solana-print-server 2>/dev/null || true
        pm2 delete solana-print-server 2>/dev/null || true
        
        # 启动应用
        pm2 start ecosystem.config.js --env production
        pm2 save
        pm2 startup
        
        echo "✅ PM2 部署完成!"
        echo "📊 查看状态: pm2 status"
        echo "📝 查看日志: pm2 logs solana-print-server"
        ;;
        
    "docker")
        echo "🐳 使用 Docker 部署..."
        
        # 检查 Docker 是否安装
        if ! command -v docker &> /dev/null; then
            echo "❌ 错误: Docker 未安装"
            exit 1
        fi
        
        # 构建镜像
        docker build -t solana-print-server .
        
        # 停止现有容器
        docker stop solana-print-server 2>/dev/null || true
        docker rm solana-print-server 2>/dev/null || true
        
        # 运行容器
        docker run -d \
            --name solana-print-server \
            -p 3000:3000 \
            -v $(pwd)/nftPriv.json:/app/nftPriv.json:ro \
            --restart unless-stopped \
            solana-print-server
        
        echo "✅ Docker 部署完成!"
        echo "📊 查看状态: docker ps"
        echo "📝 查看日志: docker logs solana-print-server"
        ;;
        
    "docker-compose")
        echo "🐳 使用 Docker Compose 部署..."
        
        # 检查 Docker Compose 是否安装
        if ! command -v docker-compose &> /dev/null; then
            echo "❌ 错误: Docker Compose 未安装"
            exit 1
        fi
        
        # 停止现有服务
        docker-compose down 2>/dev/null || true
        
        # 启动服务
        docker-compose up -d --build
        
        echo "✅ Docker Compose 部署完成!"
        echo "📊 查看状态: docker-compose ps"
        echo "📝 查看日志: docker-compose logs -f"
        ;;
        
    "vercel")
        echo "☁️ 使用 Vercel 部署..."
        
        # 检查 Vercel CLI 是否安装
        if ! command -v vercel &> /dev/null; then
            echo "📥 安装 Vercel CLI..."
            npm install -g vercel
        fi
        
        # 部署到 Vercel
        vercel --prod
        
        echo "✅ Vercel 部署完成!"
        ;;
        
    *)
        echo "❌ 不支持的部署方式: $DEPLOY_METHOD"
        echo "支持的方式: pm2, docker, docker-compose, vercel"
        exit 1
        ;;
esac

echo ""
echo "🎉 部署完成!"
echo "🌐 服务地址: http://localhost:3000"
echo "❤️ 健康检查: http://localhost:3000/health"
echo ""
echo "📚 更多信息请查看 README.md"
