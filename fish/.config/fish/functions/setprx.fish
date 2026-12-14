# 设置代理，如果传入两个参数，第一个为 IP，第二个为端口；若只传入一个参数，则 IP 固定为 127.0.0.1
function setprx --description "set proxy"
    if test (count $argv) -eq 1
        set -p argv 127.0.0.1
    else if test (count $argv) -ne 2
        echo "Usage: setprx [IP] PORT"
        return 1
    end
    set -l endpoint "$argv[1]:$argv[2]"

    set -l bypass localhost,127.0.0.1
    for name in no_proxy NO_PROXY __prx_bypass
        if set -q $name
            set bypass $$name
            break
        end
    end

    for name in http_proxy https_proxy HTTP_PROXY HTTPS_PROXY
        set -gx $name "http://$endpoint"
    end
    set -gx all_proxy "socks5h://$endpoint"
    set -gx ALL_PROXY $all_proxy
    set -gx no_proxy "$bypass"
    set -gx NO_PROXY $no_proxy
    echo "Proxy set to $endpoint"
end
