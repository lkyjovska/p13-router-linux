#!/bin/bash
# =====================================================================
# router.sh - Router Linux con iptables (P13: ejercicios 2.2, 2.7, 2.8 y 2.9)
# Maquina: chewie-lenka (Debian 13 trixie)
#
#   ens33 -> WAN 1 (NAT en casa / VMnet0 cable en el aula)
#   ens37 -> WAN 2 (VMnet1, wifi andared)
#   ens38 -> LAN 192.168.10.0/24 (VMnet10) -> devops-lenka 192.168.10.2
#   ens39 -> DMZ 192.168.11.0/24 (VMnet11) -> leia-lenka   192.168.11.2
# =====================================================================

# Hay que ejecutarlo como root (sudo)
if [ "$EUID" -ne 0 ]; then
  echo "Ejecuta el script con sudo"
  exit 1
fi

# ---------------- Variables ----------------
WAN_IF="ens33"                 # tarjeta que sale a internet (cable, VMnet0)
WAN2_IF="ens37"                # segunda pata externa (wifi, VMnet1)
LAN_NET="192.168.10.0/24"      # red LAN
DMZ_NET="192.168.11.0/24"      # red DMZ
DEVOPS="192.168.10.2"          # equipo de trabajo (LAN)
LEIA="192.168.11.2"            # servidor web (DMZ)

# IP de la WAN: se lee de la tarjeta, asi vale en casa (50.10) y en el aula (58.147)
WAN_IP=$(ip -4 -o addr show "$WAN_IF" | awk '{print $4}' | cut -d/ -f1 | head -n1)
WAN2_IP=$(ip -4 -o addr show "$WAN2_IF" | awk '{print $4}' | cut -d/ -f1 | head -n1)
WAN2_NET=$(ip -4 route show dev "$WAN2_IF" proto kernel | awk '{print $1}' | head -n1)
WAN2_GW="192.168.58.1"         # router del aula (WAN 2, wifi)
# Puerta de enlace de la WAN 1: depende de si estamos en casa o en el aula
case "$WAN_IP" in
  192.168.50.*) WAN_GW="192.168.50.2" ;;   # casa: NAT de VMware
  *)            WAN_GW="192.168.58.1" ;;   # aula: router del instituto
esac

# ---------------- 1. Reenvio de paquetes ----------------
# Sin esto el router no pasa trafico de una red a otra
sysctl -w net.ipv4.ip_forward=1 > /dev/null

# ---------------- 2. Limpiar reglas anteriores ----------------
iptables -t nat -F             # borra las reglas NAT
iptables -t mangle -F          # borra las marcas de paquetes
iptables -F FORWARD            # borra las reglas de reenvio
# iptables -F OUTPUT  (2.10: NO se vacia OUTPUT, ahi esta la regla que pone block-ping)

# ---------------- 3. Politicas por defecto ----------------
# Se deja todo abierto y solo se bloquea lo que pide el enunciado
iptables -P INPUT ACCEPT       # c) permite SSH al propio router (puerto 22)
iptables -P FORWARD ACCEPT
iptables -P OUTPUT ACCEPT

# ---------------- 4. SNAT y MASQUERADE (d) ----------------
# Regla SNAT: la LAN sale a internet con la IP fija de la WAN
iptables -t nat -A POSTROUTING -s "$LAN_NET" -o "$WAN_IF" -j SNAT --to-source "$WAN_IP"
# Regla MASQUERADE: la DMZ sale a internet con la IP que tenga la WAN en ese momento
iptables -t nat -A POSTROUTING -s "$DMZ_NET" -o "$WAN_IF" -j MASQUERADE
# (2.9) La DMZ tambien puede salir por la WAN 2, asi que tambien se disfraza por ens37
iptables -t nat -A POSTROUTING -s "$DMZ_NET" -o "$WAN2_IF" -j MASQUERADE

# ---------------- 5. DNAT: 4 reglas (a, b, c) ----------------
# "--dst-type LOCAL": solo lo que va dirigido al propio router, entre por
# el cable (.147) o por la wifi (.148)
# a) SSH por el puerto 2222 -> DevOps:22
iptables -t nat -A PREROUTING -m addrtype --dst-type LOCAL -p tcp --dport 2222 -j DNAT --to-destination "$DEVOPS:22"
# c) SSH por el puerto 2200 -> leia:22
iptables -t nat -A PREROUTING -m addrtype --dst-type LOCAL -p tcp --dport 2200 -j DNAT --to-destination "$LEIA:22"
# b) Web por el puerto 8880 -> leia:80 (nginx)
iptables -t nat -A PREROUTING -m addrtype --dst-type LOCAL -p tcp --dport 8880 -j DNAT --to-destination "$LEIA:80"
# b) Web por el puerto 8888 -> DevOps:8888 (web dockerizada)
iptables -t nat -A PREROUTING -m addrtype --dst-type LOCAL -p tcp --dport 8888 -j DNAT --to-destination "$DEVOPS:8888"

# ---------------- 5b. Balanceador de carga de ENTRADA en el puerto 80 (ejercicio 2.7) ----------------
# leia y DevOps escuchan los dos en el puerto 80.
# Regla 1: el 75 % de las conexiones al puerto 80 van a leia (al azar)
iptables -t nat -A PREROUTING -m addrtype --dst-type LOCAL -p tcp --dport 80 -m statistic --mode random --probability 0.75 -j DNAT --to-destination "$LEIA:80"
# Regla 2: las que no ha cogido la regla 1 (el 25 % restante) van a DevOps
iptables -t nat -A PREROUTING -m addrtype --dst-type LOCAL -p tcp --dport 80 -j DNAT --to-destination "$DEVOPS:80"

# ---------------- 6. No permitir ping a leia (e) ----------------
# Desde otras redes (lo que atraviesa el router)
iptables -A FORWARD -d "$LEIA" -p icmp --icmp-type echo-request -j DROP
# Desde el propio router
iptables -C OUTPUT -d "$LEIA" -p icmp --icmp-type echo-request -j DROP 2>/dev/null || iptables -A OUTPUT -d "$LEIA" -p icmp --icmp-type echo-request -j DROP

# ---------------- 6b. Limitar la salida de la LAN a ~1 Mbit/s (ejercicio 2.8) ----------------
# Va en FORWARD porque es trafico que ATRAVIESA el router (de la LAN hacia internet).
# hashlimit lleva una cuenta por cada IP de la LAN (srcip): lo que pase de 125 kB/s
# (125 x 8 = 1000 kbit/s = 1 Mbit/s) se descarta y TCP frena solo.
iptables -A FORWARD -s "$LAN_NET" -o "$WAN_IF" -m hashlimit --hashlimit-name lan_salida --hashlimit-mode srcip --hashlimit-above 125kb/s -j DROP

# ---------------- 7. Responder por la misma tarjeta (cable o wifi) ----------------
# ens33 y ens37 estan en la misma red: sin esto, chewie contestaria siempre
# por el cable aunque la peticion entrase por la wifi.
# 7.1 Las conexiones que entran por la wifi se marcan con un 2
iptables -t mangle -A PREROUTING -i "$WAN2_IF" -m conntrack --ctstate NEW -j CONNMARK --set-mark 2
# 7.2 Las respuestas de esas conexiones (del router o de leia/DevOps) llevan la marca 2
iptables -t mangle -A PREROUTING -m connmark --mark 2 -j CONNMARK --restore-mark
iptables -t mangle -A OUTPUT     -m connmark --mark 2 -j CONNMARK --restore-mark
# 7.3 Lo marcado con 2 (o que sale con la IP de la wifi) usa la tabla 100: sale por ens37
if [ -n "$WAN2_IP" ] && [ -n "$WAN2_NET" ]; then
  ip route flush table 100 2>/dev/null
  ip route add "$WAN2_NET" dev "$WAN2_IF" src "$WAN2_IP" table 100
  ip route add default via "$WAN2_GW" dev "$WAN2_IF" table 100 2>/dev/null
  # La tabla 100 tambien debe saber llegar a la LAN y a la DMZ: sin estas dos
  # rutas, lo que entra por la wifi hacia leia/DevOps (DNAT) se perdia
  ip route add "$LAN_NET" dev ens38 table 100
  ip route add "$DMZ_NET" dev ens39 table 100
  ip rule del fwmark 2 table 100 2>/dev/null
  ip rule del from "$WAN2_IP" table 100 2>/dev/null
  ip rule add fwmark 2 table 100
  ip rule add from "$WAN2_IP" table 100
fi
# 7.4 Filtro antirrebote en modo flexible (acepta entrar por una tarjeta y salir por otra)
sysctl -w net.ipv4.conf.all.rp_filter=2 > /dev/null
sysctl -w net.ipv4.conf."$WAN2_IF".rp_filter=2 > /dev/null

# ---------------- 8. Balanceo de SALIDA con dos WAN (ejercicio 2.9) ----------------
# Dos tarjetas en la misma red: cada una pregunta por ARP con su propia IP
sysctl -w net.ipv4.conf.all.arp_announce=2 > /dev/null
if [ -n "$WAN2_IP" ]; then
  # 8.1 Tabla t10 (numero 10) con su nombre
  mkdir -p /etc/iproute2/rt_tables.d
  echo "10 t10" > /etc/iproute2/rt_tables.d/t10.conf
  # 8.2 Tabla t10: la LAN (DevOps) sale SIEMPRE por la WAN 1 (ens33)
  ip route flush table t10 2>/dev/null
  ip route add default via "$WAN_GW" dev "$WAN_IF" table t10
  ip route add "$DMZ_NET" dev ens39 table t10      # para que DevOps siga llegando a leia
  # 8.3 Regla: lo que venga de la LAN mira la tabla t10
  ip rule del from "$LAN_NET" lookup t10 2>/dev/null
  ip rule add from "$LAN_NET" lookup t10 priority 1000
  # 8.4 Todo lo demas: ruta por defecto con dos salidas, 75 % ens37 / 25 % ens33
  # Solo si por la WAN 2 se llega a internet (8.8.8.8). No se prueba la puerta de enlace
  # porque el router del aula no contesta al ping. En casa la wifi no es la del aula:
  # Linux no comprueba si una salida esta viva y mandaria el 75 % a una carretera cortada
  # Al arrancar, la wifi de VMware tarda unos segundos: se prueba hasta 10 veces (unos 20 s)
  WAN2_OK=0
  for intento in $(seq 1 10); do
    if ping -c1 -W2 -I "$WAN2_IF" 8.8.8.8 > /dev/null 2>&1; then
      WAN2_OK=1
      break
    fi
    sleep 2
  done
  if [ "$WAN2_OK" -eq 1 ]; then
    ip route replace default scope global \
       nexthop via "$WAN2_GW" dev "$WAN2_IF" weight 3 \
       nexthop via "$WAN_GW"  dev "$WAN_IF"  weight 1
    echo "Balanceo de salida activado (intento $intento): 75 % $WAN2_IF / 25 % $WAN_IF"
  else
    ip route replace default via "$WAN_GW" dev "$WAN_IF"
    echo "WAN 2 sin salida: todo sale por $WAN_IF"
  fi
fi

# ---------------- 9. Mostrar el resultado ----------------
echo "IP de la WAN ($WAN_IF): $WAN_IP"
echo "IP de la wifi ($WAN2_IF): $WAN2_IP"
echo "ip_forward = $(cat /proc/sys/net/ipv4/ip_forward)"
echo "===== Tabla NAT ====="
iptables -t nat -L -n -v --line-numbers
echo "===== FORWARD y OUTPUT ====="
iptables -L FORWARD -n -v --line-numbers
iptables -L OUTPUT -n -v --line-numbers
echo "===== Rutas por origen (wifi) ====="
ip rule show | grep 100
ip route show table 100
echo "===== Balanceo de salida (2.9) ====="
ip rule show | grep t10
ip route show table t10
ip route show default
