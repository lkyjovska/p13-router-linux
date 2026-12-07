# 14. Problemas y soluciones

| Lo que pasó | Por qué | Cómo se arregló |
|---|---|---|
| iptraf: «screen too small» | Ventana demasiado pequeña | Maximizar la terminal |
| El filtro de iptraf no enseñaba nada | `y` minúscula en TCP y filtro sin volver a aplicar | `Y` mayúscula y **Apply filter** otra vez |
| `find` solo encontraba el autocompletado | Debian 13 no trae el cliente DHCP | `sudo apt install -y isc-dhcp-client` |
| El DNS dejó de ir tras usar DHCP | dhclient cambió `/etc/resolv.conf` | Volver a poner `nameserver 8.8.8.8` |
| `curl: orden no encontrada` en chewie | No estaba instalado | `sudo apt install -y curl` |
| El balanceador no funcionaba probando desde chewie | PREROUTING no ve el tráfico local | Probar **desde el PC** |
| Las reglas se perdían al reiniciar | Viven en memoria | Servicio `router.service` que ejecuta `router.sh` |
| La regla de hashlimit acabó en devops | Pestaña equivocada | Borrarla con `iptables -D` y ponerla en chewie |
| El 75 % salía por una WAN sin internet | Wifi del PC sin conectar; Linux no lo comprueba | router.sh prueba la WAN 2 antes de repartir |
| tcpdump en segundo plano «Detenido» | sudo no puede pedir contraseña en segundo plano | `sudo -v` antes |
| La regla de block-ping desaparecía al arrancar | router.sh vaciaba OUTPUT | No vaciar OUTPUT y usar `-C … \|\| -A` |
| Comandos de PowerShell escritos en chewie | Pestaña equivocada | Mirar el prompt: `PS C:\` es el PC, `lenka@chewie-lenka` es chewie |

!!! tip "La lección más útil"
    **Mira siempre el prompt antes de pegar un comando.** La mitad de los errores fueron por escribir en la máquina equivocada.
