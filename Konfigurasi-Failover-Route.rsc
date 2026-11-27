/ip route
add check-gateway=ping comment=Default-INPUT1 disabled=no distance=1 \
    dst-address=0.0.0.0/0 gateway=8.8.8.8 pref-src="" routing-table=main \
    scope=30 suppress-hw-offload=no target-scope=30
add comment=Default-INPUT2 disabled=no distance=2 dst-address=0.0.0.0/0 \
    gateway=1.1.1.1 pref-src="" routing-table=main scope=30 \
    suppress-hw-offload=no target-scope=31
add check-gateway=ping comment=Route-Via-INPUT2 disabled=no distance=1 \
    dst-address=0.0.0.0/0 gateway=1.1.1.1 pref-src="" routing-table=INPUT2 \
    scope=30 suppress-hw-offload=no target-scope=31
add check-gateway=ping comment=Route-Via-INPUT1 disabled=no distance=1 \
    dst-address=0.0.0.0/0 gateway=8.8.8.8 pref-src="" routing-table=INPUT1 \
    scope=30 suppress-hw-offload=no target-scope=30
add comment=Check-Gateway-INPUT1 disabled=no distance=1 dst-address=\
    8.8.8.8/32 gateway=192.168.10.1 pref-src="" routing-table=main scope=30 \
    suppress-hw-offload=no target-scope=10
add comment=Check-Gateway-INPUT2 disabled=no dst-address=1.1.1.1/32 gateway=\
    192.168.11.1 routing-table=main scope=31 suppress-hw-offload=no \
    target-scope=10
add comment=TO-INPUT1<-INPUT2 disabled=no distance=2 dst-address=0.0.0.0/0 \
    gateway=1.1.1.1 pref-src="" routing-table=INPUT1 scope=30 \
    suppress-hw-offload=no target-scope=31
add comment=TO-INPUT2<-INPUT1 disabled=no distance=2 dst-address=0.0.0.0/0 \
    gateway=8.8.8.8 pref-src="" routing-table=INPUT2 scope=30 \
    suppress-hw-offload=no target-scope=30
