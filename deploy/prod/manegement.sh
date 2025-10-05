#!/bin/bash

# 所有服务脚本
services=(
    ruyuan-eshop-address.sh
    ruyuan-eshop-customer.sh
    ruyuan-eshop-fulfill.sh
    ruyuan-eshop-gateway.sh
    ruyuan-eshop-inventory.sh
    ruyuan-eshop-market.sh
    ruyuan-eshop-order.sh
    ruyuan-eshop-pay.sh
    ruyuan-eshop-product.sh
    ruyuan-eshop-risk.sh
    ruyuan-eshop-tms.sh
    ruyuan-eshop-wms.sh
)

ACTION=$1

if [[ -z "$ACTION" ]]; then
    echo "用法: $0 {start|stop|restart}"
    exit 1
fi

case "$ACTION" in
    start)
        echo "=============================="
        echo " 一键启动所有服务 "
        echo "=============================="
        for service in "${services[@]}"; do
            echo ">>> 启动 $service ..."
            bash "$service" start
            sleep 2
        done
        echo "=============================="
        echo " 所有服务已启动完成 "
        echo "=============================="
        ;;
    stop)
        echo "=============================="
        echo " 一键关闭所有服务 "
        echo "=============================="
        for service in "${services[@]}"; do
            echo ">>> 关闭 $service ..."
            bash "$service" stop
            sleep 1
        done
        echo "=============================="
        echo " 所有服务已关闭完成 "
        echo "=============================="
        ;;
    restart)
        echo "=============================="
        echo " 一键重启所有服务 "
        echo "=============================="
        for service in "${services[@]}"; do
            echo ">>> 重启 $service ..."
            bash "$service" stop
            sleep 1
            bash "$service" start
            sleep 2
        done
        echo "=============================="
        echo " 所有服务已重启完成 "
        echo "=============================="
        ;;
    *)
        echo "无效参数: $ACTION"
        echo "用法: $0 {start|stop|restart}"
        exit 1
        ;;
esac

