# Glosario para no perderse

| Palabra | Explicación para humanos |
|---|---|
| **Router** | Aparato (o máquina) que pasa paquetes de una red a otra |
| **Pata / interfaz** | Cada tarjeta de red del router (ens33, ens37…) |
| **WAN** | La red de fuera |
| **LAN** | La red interna, la de trabajo |
| **DMZ** | Zona para servidores que se enseñan al público |
| **iptables** | El programa de Linux para poner las reglas del cortafuegos |
| **DNAT** | Cambiar el **destino** de un paquete (abrir puertos) |
| **SNAT / MASQUERADE** | Cambiar el **origen** de un paquete (salir a internet) |
| **PREROUTING / POSTROUTING** | Momento de entrada / de salida del paquete en el router |
| **FORWARD** | Paquetes que solo están de paso por el router |
| **.pcap** | Fichero con paquetes grabados |
| **DHCP** | Servicio que reparte IPs automáticamente |
| **DORA** | Discover, Offer, Request, Ack: los 4 pasos de DHCP |
| **APIPA** | IP automática 169.254.x.x cuando no hay DHCP |
| **mDNS / Bonjour** | Nombres `.local` sin servidor DNS |
| **PTR** | Registro DNS que dice el nombre de una IP |
| **Balanceador** | Reparte visitas entre varios servidores |
| **systemd / servicio** | Lo que arranca programas solos al encender |
| **hashlimit** | Módulo de iptables que cuenta el tráfico de cada IP y actúa si se pasa |
| **Tabla de rutas** | Mapa de carreteras de Linux. Puede haber varios (`main`, `t10`, `100`) |
| **ip rule** | Regla que dice qué mapa usar según de dónde viene el paquete |
| **multipath / nexthop** | Ruta con varias salidas, cada una con su peso |
| **pre-up / post-down** | Órdenes que se ejecutan antes de levantar / después de bajar una tarjeta |
| **if-pre-up.d** | Carpeta de scripts que se ejecutan con **cualquier** tarjeta |
| **registro A** | Registro DNS que dice la IP de un nombre |
