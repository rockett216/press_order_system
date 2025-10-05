#!/bin/bash

# 查找所有包含 spring-boot-maven-plugin 的 pom.xml
find . -name "pom.xml" -type f | while read pom; do
    if grep -q "spring-boot-maven-plugin" "$pom" && [[ "$pom" != "./pom.xml" ]]; then
        echo "Processing: $pom"
        
        # 移除插件中显式声明的版本和依赖
        # 这里建议手动修改，或者使用更复杂的 sed/awk 脚本
    fi
done
