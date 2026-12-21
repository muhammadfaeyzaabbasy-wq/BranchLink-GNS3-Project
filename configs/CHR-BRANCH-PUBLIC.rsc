# 2026-12-21 17:25:48 by RouterOS 7.24.8
#
/interface ethernet
set [ find default-name=ether2 ] disable-running-check=no name=BRANCH-LAN
set [ find default-name=ether1 ] disable-running-check=no name=HQ-UPLINK
set [ find default-name=ether3 ] disable-running-check=no
set [ find default-name=ether4 ] disable-running-check=no
set [ find default-name=ether5 ] disable-running-check=no
/interface pppoe-client
add disabled=no interface=HQ-UPLINK name=PPPOE-HQ service-name=BRANCHLINK \
    user=branch-link
/ip pool
add name=POOL-BRANCH ranges=10.20.10.100-10.20.10.199
/ip dhcp-server
add address-pool=POOL-BRANCH interface=BRANCH-LAN lease-time=1d name=\
    DHCP-BRANCH
/ip address
add address=10.255.0.2/30 comment="Branch HQ Transit" interface=HQ-UPLINK \
    network=10.255.0.0
add address=10.20.10.1/24 comment="Branch LAN Gateway" interface=BRANCH-LAN \
    network=10.20.10.0
/ip dhcp-server network
add address=10.20.10.0/24 dns-server=10.20.10.1 gateway=10.20.10.1
/ip dns
set allow-remote-requests=yes servers=1.1.1.1,8.8.8.8
/ip firewall filter
add action=accept chain=input comment="INPUT - Allow Established Related" \
    connection-state=established,related
add action=drop chain=input comment="INPUT - Drop Invalid" connection-state=\
    invalid
add action=accept chain=input comment="INPUT - Allow ICMP Staff" protocol=\
    icmp src-address=10.10.10.0/24
add action=accept chain=input comment="INPUT - Allow ICMP Branch" protocol=\
    icmp src-address=10.20.10.0/24
add action=accept chain=input comment="INPUT - DNS Branch UDP" dst-port=53 \
    protocol=udp src-address=10.20.10.0/24
add action=accept chain=input comment="INPUT - DNS Branch TCP" dst-port=53 \
    protocol=tcp src-address=10.20.10.0/24
add action=accept chain=input comment="INPUT - DHCP Branch" dst-port=67 \
    in-interface=BRANCH-LAN protocol=udp
add action=accept chain=input comment="INPUT - Allow ICMP Transit" protocol=\
    icmp src-address=10.255.0.0/30
add action=accept chain=input comment="INPUT - Allow ICMP PPPoE" protocol=\
    icmp src-address=10.255.1.0/24
add action=accept chain=input comment="INPUT - Allow WinBox from GNS3 VM" \
    dst-address=10.255.1.10 dst-port=8291 protocol=tcp src-address=\
    192.168.122.1
add action=drop chain=input comment="INPUT - Drop All Other Traffic"
add action=accept chain=forward comment="FORWARD - Allow Established Related" \
    connection-state=established,related
add action=drop chain=forward comment="FORWARD - Drop Invalid" \
    connection-state=invalid
add action=drop chain=forward comment="FORWARD - Block Guest to Branch" \
    dst-address=10.20.10.0/24 src-address=10.10.20.0/24
add action=drop chain=forward comment="FORWARD - Block Branch to Guest" \
    dst-address=10.10.20.0/24 src-address=10.20.10.0/24
add action=accept chain=forward comment="FORWARD - Staff to Branch" \
    dst-address=10.20.10.0/24 src-address=10.10.10.0/24
add action=accept chain=forward comment="FORWARD - Branch to Staff" \
    dst-address=10.10.10.0/24 src-address=10.20.10.0/24
add action=accept chain=forward comment=\
    "FORWARD - Branch to Internet via PPPoE" out-interface=PPPOE-HQ \
    src-address=10.20.10.0/24
add action=accept chain=forward comment="FORWARD - Branch to Internet" \
    out-interface=HQ-UPLINK src-address=10.20.10.0/24
add action=drop chain=forward comment="FORWARD - Drop All Other Traffic"
/ip route
add comment="Route to HQ Staff" distance=5 dst-address=10.10.10.0/24 gateway=\
    10.255.0.1
add comment="Route to HQ Guest" distance=5 dst-address=10.10.20.0/24 gateway=\
    10.255.0.1
add comment="Default Route via HQ" distance=5 dst-address=0.0.0.0/0 gateway=\
    10.255.0.1
add comment="Route to HQ Staff via PPPoE" distance=1 dst-address=\
    10.10.10.0/24 gateway=10.255.1.1
add comment="Route to HQ Guest via PPPoE" distance=1 dst-address=\
    10.10.20.0/24 gateway=10.255.1.1
add comment="Default Route via PPPoE" distance=1 dst-address=0.0.0.0/0 \
    gateway=10.255.1.1
/system clock
set time-zone-name=Asia/Jakarta
/system identity
set name=CHR-BRANCH
