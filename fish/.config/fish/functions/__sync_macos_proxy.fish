function __sync_macos_proxy
    set -l settings (scutil --proxy)
    or return
    set settings (string trim -- $settings)

    for protocol in HTTP HTTPS SOCKS
        set -l name (string lower $protocol)_proxy
        set -l scheme http
        if test $protocol = SOCKS
            set name all_proxy
            set scheme socks5h
        end

        set -eg $name
        contains -- $protocol"Enable : 1" $settings; or continue
        set -l host (string replace -f $protocol"Proxy : " '' -- $settings)
        set -l port (string replace -f $protocol"Port : " '' -- $settings)
        if test -n "$host"; and test -n "$port"
            set -gx $name "$scheme://$host:$port"
        end
    end

    set -l start (contains -i 'ExceptionsList : <array> {' $settings)
    or return 0
    set -l bypass (string split , -- $no_proxy)
    for line in $settings[$start..-1]
        test "$line" = '}'; and break
        set -l item (string match -rg '^[0-9]+ : (.+)$' -- $line)
        or continue
        if string match -qr '^(\d{1,3}\.){1,3}\*$' -- $item
            set -l prefix (string split . (string replace -r '\.\*$' '' -- $item))
            set -l bits (math (count $prefix) x 8)
            set -a prefix 0 0 0
            set item (string join . $prefix[1..4])/$bits
        else
            set item (string replace -r '^\*\.?(.+)$' '$1' -- $item)
        end
        contains -- $item $bypass; or set -a bypass $item
    end
    set -gx no_proxy (string join , -- $bypass)
end
