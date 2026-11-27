/ip firewall mangle
add action=accept chain=prerouting comment=ACCEPT-TRAFFIC-LOKAL-IP \
    dst-address-list=IP-LOCAL
add action=mark-connection chain=prerouting comment=MARK-CONN-INPUT1 \
    connection-state=established,new new-connection-mark=CONN-INPUT1 \
    passthrough=yes per-connection-classifier=both-addresses-and-ports:3/0 \
    src-address-type=!local
add action=mark-connection chain=prerouting comment=MARK-CONN-INPUT1 \
    connection-state=established,new new-connection-mark=CONN-INPUT1 \
    passthrough=yes per-connection-classifier=both-addresses-and-ports:3/1 \
    src-address-type=!local
add action=mark-connection chain=prerouting comment=MARK-CONN-INPUT2 \
    connection-state=established,new new-connection-mark=CONN-INPUT2 \
    passthrough=yes per-connection-classifier=both-addresses-and-ports:3/2 \
    src-address-type=!local
add action=mark-routing chain=prerouting comment=MARK-ROUTE-INPUT1 \
    connection-mark=CONN-INPUT1 new-routing-mark=INPUT1 passthrough=no
add action=mark-routing chain=prerouting comment=MARK-ROUTE-INPUT2 \
    connection-mark=CONN-INPUT2 new-routing-mark=INPUT2 passthrough=no
