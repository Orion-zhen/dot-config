# 取消代理设置
function unprx --description "unset proxy"
    if set -q no_proxy
        set -g __prx_bypass "$no_proxy"
    else if set -q NO_PROXY
        set -g __prx_bypass "$NO_PROXY"
    end

    set -l removed
    for name in http_proxy https_proxy all_proxy no_proxy HTTP_PROXY HTTPS_PROXY ALL_PROXY NO_PROXY
        if set -q $name
            set -e $name
            set -a removed $name
        end
    end
    if set -q removed[1]
        echo "Unset $removed"
    else
        echo "No proxies are set yet"
    end
end
