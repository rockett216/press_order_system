#!/bin/bash

# 遍历所有 ruyuan-eshop-*.sh 文件，排除 order 模块
for file in ruyuan-eshop-*.sh; do
    if [[ "$file" == "ruyuan-eshop-order.sh" ]]; then
        echo "跳过文件: $file"
        continue
    fi

    echo "修改文件: $file"
    # 把 -Xms256m 和 -Xmx1024m 替换为 -Xms256m -Xmx256m
    sed -i 's/-Xms[0-9]\+m/-Xms256m/g; s/-Xmx[0-9]\+m/-Xmx256m/g' "$file"
done

echo "修改完成！"

