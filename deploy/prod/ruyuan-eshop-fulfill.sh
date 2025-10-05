#!/bin/bash

# 修改APP_NAME为云效上的应用名
APP_NAME=ruyuan-eshop-fulfill


PROG_NAME=$0
ACTION=$1
APP_START_TIMEOUT=60    # 等待应用启动的时间
APP_PORT=8007          # 应用端口
HEALTH_CHECK_URL=http://127.0.0.1:${APP_PORT}/actuator/health  # 应用健康检查URL
APP_HOME=../../${APP_NAME}-service # 工程目录
JAR_NAME=${APP_HOME}/target/${APP_NAME}*.jar # jar包的名字
JAVA_OUT=${APP_HOME}/logs/start.log  #应用的启动日志
publicIp=$(curl -X GET  'ifconfig.co')
echo $publicIp
# 创建出相关目录
mkdir -p ${APP_HOME}
mkdir -p ${APP_HOME}/logs
usage() {
    echo "Usage: $PROG_NAME {start|stop|restart}"
    exit 2
}

health_check() {
    exptime=0
    echo "checking ${HEALTH_CHECK_URL}"
    while true
        do
            status_code=`/usr/bin/curl -L -o /dev/null --connect-timeout 5 -s -w %{http_code}  ${HEALTH_CHECK_URL}`
            if [ "$?" != "0" ]; then
               echo -n -e "\rapplication not started"
            else
                echo "code is $status_code"
                if [ "$status_code" == "200" ];then
                    break
                fi
            fi
            sleep 1
            ((exptime++))

            echo -e "\rWait app to pass health check: $exptime..."

            if [ $exptime -gt ${APP_START_TIMEOUT} ]; then
                echo 'app start failed'
               exit 1
            fi
        done
    echo "check ${HEALTH_CHECK_URL} success"
}
start_application() {
    echo "starting java process"
    nohup java -server \
        -Xms512m \
        -Xmx512m \
        -XX:+UseG1GC \
        -XX:+PrintGCDetails \
        -XX:+PrintGCDateStamps \
        -Xloggc:${APP_HOME}/logs/gc.log \
        -Dlogging.level.io.seata=INFO \
        -jar ${JAR_NAME} \
        --spring.cloud.nacos.config.server-addr=127.0.0.1:8848 \
        --spring.profiles.active=prod \
        --seata.enabled=true \
        --seata.enable-auto-data-source-proxy=false \
        --seata.application-id=ruyuan-eshop-fulfill \
        --seata.tx-service-group=default \
        --seata.service.vgroup-mapping.default=default \
        --seata.service.grouplist.default=127.0.0.1:8091 \
        --seata.registry.type=nacos \
        --seata.registry.nacos.application=seata-server \
        --seata.registry.nacos.server-addr=127.0.0.1:8848 \
        --seata.registry.nacos.namespace=seata \
        --seata.registry.nacos.group=SEATA_GROUP \
        --seata.registry.nacos.cluster=default \
        --seata.registry.nacos.username=nacos \
        --seata.registry.nacos.password=nacos \
        --seata.config.type=nacos \
        --seata.config.nacos.server-addr=127.0.0.1:8848 \
        --seata.config.nacos.namespace=seata \
        --seata.config.nacos.group=SEATA_GROUP \
        --seata.config.nacos.username=nacos \
        --seata.config.nacos.password=nacos \
        --seata.config.nacos.data-id=seataServer.properties \
        > ${JAVA_OUT} 2>&1 &
}

stop_application() {
   checkjavapid=`ps -ef | grep java | grep ${APP_NAME} | grep -v grep |grep -v 'deploy.sh'| awk '{print$2}'`
   
   if [[ ! $checkjavapid ]];then
      echo -e "\rno java process"
      return
   fi

   echo "stop java process"
   times=60
   for e in $(seq 60)
   do
        sleep 1
        COSTTIME=$(($times - $e ))
        checkjavapid=`ps -ef | grep java | grep ${APP_NAME} | grep -v grep |grep -v 'deploy.sh'| awk '{print$2}'`
        if [[ $checkjavapid ]];then
            kill -9 $checkjavapid
            echo -e  "\r        -- stopping java lasts `expr $COSTTIME` seconds."
        else
            echo -e "\rjava process has exited"
            break;
        fi
   done
   echo ""
}
start() {
    start_application
    health_check
}
stop() {
    stop_application
}
case "$ACTION" in
    start)
        start
    ;;
    stop)
        stop
    ;;
    restart)
        stop
        start
    ;;
    *)
        usage
    ;;
esac
