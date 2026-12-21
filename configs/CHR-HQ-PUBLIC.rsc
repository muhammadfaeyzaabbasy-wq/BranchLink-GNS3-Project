# 2026-12-21 17:25:24 by RouterOS 7.24.8
#
/interface ethernet
set [ find default-name=ether4 ] disable-running-check=no name=BRANCH-UPLINK
set [ find default-name=ether3 ] disable-running-check=no name=GUEST-LAN
set [ find default-name=ether2 ] disable-running-check=no name=STAFF-LAN
set [ find default-name=ether1 ] disable-running-check=no name=WAN-HQ
set [ find default-name=ether5 ] disable-running-check=no
/ip pool
add name=POOL-STAFF ranges=10.10.10.100-10.10.10.199
add name=POOL-GUEST ranges=10.10.20.100-10.10.20.199
add name=POOL-PPPOE ranges=10.255.1.2-10.255.1.10
/ip dhcp-server
add address-pool=POOL-STAFF interface=STAFF-LAN lease-time=1d name=DHCP-STAFF
add address-pool=POOL-GUEST interface=GUEST-LAN lease-time=1d name=DHCP-GUEST
/ppp profile
add local-address=10.255.1.1 name=PROFILE-BRANCH only-one=yes remote-address=\
    POOL-PPPOE use-encryption=no
/queue type
add kind=pcq name=PCQ-GUEST-DOWN pcq-classifier=dst-address pcq-rate=256k
add kind=pcq name=PCQ-GUEST-UP pcq-classifier=src-address pcq-rate=128k
/queue simple
add max-limit=256k/512k name=QOS-GUEST queue=PCQ-GUEST-UP/PCQ-GUEST-DOWN \
    target=10.10.20.0/24
/interface pppoe-server server
add authentication=pap,chap default-profile=PROFILE-BRANCH disabled=no \
    interface=BRANCH-UPLINK one-session-per-host=yes service-name=BRANCHLINK
/ip address
add address=10.10.10.1/24 comment="HQ Staff Gateway" interface=STAFF-LAN \
    network=10.10.10.0
add address=10.10.20.1/24 comment="HQ Guest Gateway" interface=GUEST-LAN \
    network=10.10.20.0
add address=10.255.0.1/30 comment="HQ Branch Transit" interface=BRANCH-UPLINK \
    network=10.255.0.0
/ip dhcp-client
add interface=WAN-HQ name=client1
/ip dhcp-server network
add address=10.10.10.0/24 dns-server=10.10.10.1 gateway=10.10.10.1
add address=10.10.20.0/24 dns-server=10.10.20.1 gateway=10.10.20.1
/ip dns
set allow-remote-requests=yes servers=1.1.1.1,8.8.8.8
/ip firewall filter
add action=drop chain=input comment="INPUT - Block Guest to PPPoE Local" \
    dst-address=10.255.1.1 src-address=10.10.20.0/24
add action=accept chain=input comment="INPUT - Allow Established Related" \
    connection-state=established,related
add action=drop chain=input comment="INPUT - Drop Invalid" connection-state=\
    invalid
add action=accept chain=input comment="INPUT - Allow ICMP Staff" protocol=\
    icmp src-address=10.10.10.0/24
add action=accept chain=input comment="INPUT - Allow ICMP Guest" protocol=\
    icmp src-address=10.10.20.0/24
add action=accept chain=input comment="INPUT - Allow ICMP Branch" protocol=\
    icmp src-address=10.20.10.0/24
add action=accept chain=input comment="INPUT - DNS Staff UDP" dst-port=53 \
    protocol=udp src-address=10.10.10.0/24
add action=accept chain=input comment="INPUT - DNS Staff TCP" dst-port=53 \
    protocol=tcp src-address=10.10.10.0/24
add action=accept chain=input comment="INPUT - DNS Guest UDP" dst-port=53 \
    protocol=udp src-address=10.10.20.0/24
add action=accept chain=input comment="INPUT - DNS Guest TCP" dst-port=53 \
    protocol=tcp src-address=10.10.20.0/24
add action=accept chain=input comment="INPUT - DNS Branch UDP" dst-port=53 \
    protocol=udp src-address=10.20.10.0/24
add action=accept chain=input comment="INPUT - DNS Branch TCP" dst-port=53 \
    protocol=tcp src-address=10.20.10.0/24
add action=accept chain=input comment="INPUT - WinBox Staff" dst-port=8291 \
    protocol=tcp src-address=10.10.10.0/24
add action=accept chain=input comment="INPUT - WinBox Branch" dst-port=8291 \
    protocol=tcp src-address=10.20.10.0/24
add action=accept chain=input comment="INPUT - Allow ICMP Transit" protocol=\
    icmp src-address=10.255.0.0/30
add action=accept chain=input comment="INPUT - Allow ICMP PPPoE" protocol=\
    icmp src-address=10.255.1.0/24
add action=accept chain=input comment="INPUT - Allow WinBox from GNS3 VM" \
    dst-address=192.168.122.17 dst-port=8291 protocol=tcp src-address=\
    192.168.122.1
add action=drop chain=input comment="INPUT - Drop All Other Traffic"
add action=accept chain=forward comment="FORWARD - Allow Established Related" \
    connection-state=established,related
add action=drop chain=forward comment="FORWARD - Drop Invalid" \
    connection-state=invalid
add action=drop chain=forward comment="FORWARD - Block Guest to Staff" \
    dst-address=10.10.10.0/24 src-address=10.10.20.0/24
add action=drop chain=forward comment="FORWARD - Block Guest to Branch" \
    dst-address=10.20.10.0/24 src-address=10.10.20.0/24
add action=drop chain=forward comment="FORWARD - Block Guest to Transit" \
    dst-address=10.255.0.0/30 src-address=10.10.20.0/24
add action=drop chain=forward comment="FORWARD - Block Guest to PPPoE" \
    dst-address=10.255.1.0/24 src-address=10.10.20.0/24
add action=accept chain=forward comment="FORWARD - Staff to Branch" \
    dst-address=10.20.10.0/24 src-address=10.10.10.0/24
add action=accept chain=forward comment="FORWARD - Branch to Staff" \
    dst-address=10.10.10.0/24 src-address=10.20.10.0/24
add action=accept chain=forward comment="FORWARD - Staff to Internet" \
    out-interface=WAN-HQ src-address=10.10.10.0/24
add action=accept chain=forward comment="FORWARD - Guest to Internet" \
    out-interface=WAN-HQ src-address=10.10.20.0/24
add action=accept chain=forward comment="FORWARD - Branch to Internet" \
    out-interface=WAN-HQ src-address=10.20.10.0/24
add action=accept chain=forward comment="FORWARD - Transit to Internet" \
    out-interface=WAN-HQ src-address=10.255.0.0/30
add action=accept chain=forward comment="FORWARD - PPPoE DNS UDP" dst-port=53 \
    out-interface=WAN-HQ protocol=udp src-address=10.255.1.10
add action=accept chain=forward comment="FORWARD - PPPoE DNS TCP" dst-port=53 \
    out-interface=WAN-HQ protocol=tcp src-address=10.255.1.10
add action=accept chain=forward comment="FORWARD - WinBox GNS3 VM to Branch" \
    dst-address=10.255.1.10 dst-port=8291 protocol=tcp src-address=\
    192.168.122.1
add action=drop chain=forward comment="FORWARD - Drop All Other Traffic"
/ip firewall nat
add action=masquerade chain=srcnat comment="NAT LAN to Internet" \
    out-interface=WAN-HQ
/ip route
add comment="Route to Branch LAN" distance=5 dst-address=10.20.10.0/24 \
    gateway=10.255.0.2
add comment="Route to Branch LAN via PPPoE" distance=1 dst-address=\
    10.20.10.0/24 gateway=10.255.1.10
/ppp secret
add name=branch-link profile=PROFILE-BRANCH service=pppoe
/system clock
set time-zone-name=Asia/Jakarta
/system identity
set name=CHR-HQ
/tool netwatch
add comment="NETWATCH - Branch PPPoE" host=10.255.1.10 interval=10s timeout=\
    2s type=simple
