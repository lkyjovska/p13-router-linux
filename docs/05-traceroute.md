# 5. ¿Por qué pata sale? traceroute

!!! abstract "En una frase"
    `ip route get` te dice **por qué puerta** saldría un paquete, y `traceroute` te enseña **todas las paradas** del camino.

!!! tip "Analogía"
    `ip route get` es preguntar al GPS «¿por qué salida de la rotonda voy?». `traceroute` es apuntar cada pueblo por el que pasas.

## La decisión: ip route get

🛡️ **chewie**

```bash
ip route get 1.1.1.1
ip route get 192.168.11.2
```

![ip route get](img/24_ip_route_get.png)

| Destino | `dev` (pata) | ¿Por qué? |
|---|---|---|
| Internet (8.8.8.8, 1.1.1.1) | **ens33** `via 192.168.50.2` | Todo lo de fuera va por la WAN |
| devops 192.168.10.2 | **ens38** | Red enchufada directamente (LAN) |
| leia 192.168.11.2 | **ens39** | Red enchufada directamente (DMZ) |

`via` solo sale cuando hace falta otro router por el camino.

## El camino: traceroute

🛡️ **chewie**

```bash
sudo traceroute -n -T -p 443 -i ens33 9.9.9.9
traceroute -n -i ens39 192.168.11.2
```

![traceroute](img/24b_traceroute_patas.png)

`-i` obliga a salir por una pata concreta. Para guardarlo en un fichero se añade `| tee ~/traceroute_chewie.txt`.

!!! question "¿Y por qué llega a leia si el ping está bloqueado?"
    El traceroute de Linux usa **UDP** y el bloqueo solo afecta al ping (ICMP).
