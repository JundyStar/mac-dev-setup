#!/bin/bash

# Docker 服务管理脚本
# 用于启动、停止、重启 docker-compose 中的服务

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
COMPOSE_FILE="$PROJECT_ROOT/Dev/docker-services/docker-compose.yml"

# 检查 docker 是否安装
if ! command -v docker &> /dev/null; then
    echo "错误: Docker 未安装"
    echo "请先安装 Docker: https://www.docker.com/get-started"
    exit 1
fi

# 检查 docker-compose 是否安装
if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo "错误: docker-compose 未安装"
    echo "请先安装 docker-compose"
    exit 1
fi

# 使用 docker compose (新版本) 或 docker-compose (旧版本)
if docker compose version &> /dev/null; then
    DOCKER_COMPOSE="docker compose"
else
    DOCKER_COMPOSE="docker-compose"
fi

# 函数：启动服务
start_services() {
    echo "启动 Docker 服务..."
    cd "$PROJECT_ROOT"
    $DOCKER_COMPOSE -f "$COMPOSE_FILE" up -d
    echo ""
    echo "服务已启动，使用以下命令查看状态:"
    echo "  $DOCKER_COMPOSE -f $COMPOSE_FILE ps"
    echo ""
    echo "查看日志:"
    echo "  $DOCKER_COMPOSE -f $COMPOSE_FILE logs -f"
}

# 函数：停止服务
stop_services() {
    echo "停止 Docker 服务..."
    cd "$PROJECT_ROOT"
    $DOCKER_COMPOSE -f "$COMPOSE_FILE" down
    echo "服务已停止"
}

# 函数：重启服务
restart_services() {
    echo "重启 Docker 服务..."
    cd "$PROJECT_ROOT"
    $DOCKER_COMPOSE -f "$COMPOSE_FILE" restart
    echo "服务已重启"
}

# 函数：查看状态
status_services() {
    echo "Docker 服务状态:"
    cd "$PROJECT_ROOT"
    $DOCKER_COMPOSE -f "$COMPOSE_FILE" ps
}

# 函数：查看日志
logs_services() {
    cd "$PROJECT_ROOT"
    $DOCKER_COMPOSE -f "$COMPOSE_FILE" logs -f
}

# 函数：显示帮助信息
show_help() {
    echo "Docker 服务管理脚本"
    echo ""
    echo "用法: $0 [命令]"
    echo ""
    echo "命令:"
    echo "  start    启动所有服务"
    echo "  stop     停止所有服务"
    echo "  restart  重启所有服务"
    echo "  status   查看服务状态"
    echo "  logs     查看服务日志（实时）"
    echo "  help     显示帮助信息"
    echo ""
    echo "示例:"
    echo "  $0 start    # 启动服务"
    echo "  $0 stop     # 停止服务"
    echo "  $0 logs     # 查看日志"
}

# 主逻辑
case "${1:-help}" in
    start)
        start_services
        ;;
    stop)
        stop_services
        ;;
    restart)
        restart_services
        ;;
    status)
        status_services
        ;;
    logs)
        logs_services
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        echo "未知命令: $1"
        echo ""
        show_help
        exit 1
        ;;
esac

