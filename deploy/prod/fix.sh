cat > /tmp/fix_fulfill_script.sh << 'EOF'
#!/bin/bash

SCRIPT_FILE="/root/prod/ruyuan-eshop-fulfill/ruyuan-eshop-fulfill.sh"

# 备份原脚本
cp "$SCRIPT_FILE" "$SCRIPT_FILE.backup.$(date +%Y%m%d_%H%M%S)"

# 查找并替换 start_application 函数
sed -i '/^start_application() {/,/^}/ {
  /^start_application() {/!{
    /^}/!d
  }
}' "$SCRIPT_FILE"

# 在 start_application() { 后面插入新的函数体
sed -i '/^start_application() {/a\
    echo "starting java process"\
    nohup java -server -Xms512m -Xmx512m \\\
        -XX:+UseG1GC \\\
        -Dlogging.level.io.seata=INFO \\\
        -jar ${JAR_NAME} \\\
        --spring.cloud.nacos.config.server-addr=127.0.0.1:8848 \\\
        --spring.profiles.active=prod \\\
        --seata.enabled=true \\\
        --seata.enable-auto-data-source-proxy=false \\\
        --seata.application-id=ruyuan-eshop-fulfill \\\
        --seata.tx-service-group=default \\\
        --seata.service.vgroup-mapping.default=default \\\
        --seata.service.grouplist.default=127.0.0.1:8091 \\\
        --seata.registry.type=nacos \\\
        --seata.registry.nacos.application=seata-server \\\
        --seata.registry.nacos.server-addr=127.0.0.1:8848 \\\
        --seata.registry.nacos.namespace=seata \\\
        --seata.registry.nacos.group=SEATA_GROUP \\\
        --seata.registry.nacos.cluster=default \\\
        --seata.registry.nacos.username=nacos \\\
        --seata.registry.nacos.password=nacos \\\
        --seata.config.type=nacos \\\
        --seata.config.nacos.server-addr=127.0.0.1:8848 \\\
        --seata.config.nacos.namespace=seata \\\
        --seata.config.nacos.group=SEATA_GROUP \\\
        --seata.config.nacos.username=nacos \\\
        --seata.config.nacos.password=nacos \\\
        --seata.config.nacos.data-id=seataServer.properties \\\
        > ${JAVA_OUT} 2>&1 &\
    echo "started java process"
' "$SCRIPT_FILE"

echo "脚本已修复，备份文件：$SCRIPT_FILE.backup.*"
echo "现在可以重启服务了"
EOF

chmod +x /tmp/fix_fulfill_script.sh
/tmp/fix_fulfill_script.sh
