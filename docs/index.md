# P13 · Router Linux con 4 patas

!!! abstract "En una frase"
    He convertido una máquina Debian en un **router** que separa tres zonas (fuera, oficina y escaparate) y decide qué tráfico pasa entre ellas. Después lo he espiado con herramientas de red, he jugado con DHCP y he montado un **balanceador de carga**.

## La idea, como si tuvieras 5 años

Imagina un **edificio** con un **portero**:

| En el edificio | En la práctica | Qué es |
|---|---|---|
| La calle | **WAN** (internet, la red de casa o del aula) | Lo de fuera: no te fías |
| El portero | **chewie-lenka** | El router: decide quién pasa y a dónde |
| La oficina | **LAN** 192.168.10.0/24 con **devops-lenka** | Donde se trabaja: privado |
| El escaparate | **DMZ** 192.168.11.0/24 con **leia-lenka** | Lo que se enseña al público: la web |

Nadie de la calle entra directamente a la oficina ni al escaparate: llama a la puerta del portero (un **puerto** de chewie) y el portero le acompaña a la sala que toca.

## El mapa

```mermaid
flowchart TB
  PROF["PC Windows / PC de la profesora<br/>(fuera del router)"]
  WAN["Red externa<br/>Aula: 192.168.58.0/24 (puerta 58.1) - VMnet0 cable<br/>Casa: 192.168.50.0/24 (puerta 50.2) - NAT VMnet8"]
  WIFI["andared (Wi-Fi del instituto)<br/>VMnet1 - 192.168.58.0/24"]
  INT(("Internet"))
  subgraph R[" "]
    E37["ens37<br/>192.168.58.148"]
    E33["ens33 WAN<br/>192.168.58.147 (aula) / 192.168.50.10 (casa)"]
    E38["ens38<br/>192.168.10.1"]
    E39["ens39<br/>192.168.11.1"]
    RT["chewie-lenka<br/>ROUTER - Debian 13 trixie server<br/>iptables - ip_forward = 1"]
  end
  subgraph LAN["LAN - 192.168.10.0/24 - VMnet10"]
    DEV["devops-lenka<br/>Debian 13 trixie<br/>192.168.10.2 - puerta 192.168.10.1<br/>Docker: nginx en el 8888"]
  end
  subgraph DMZ["DMZ - 192.168.11.0/24 - VMnet11"]
    LEIA["leia-lenka<br/>Debian 13 trixie<br/>192.168.11.2 - puerta 192.168.11.1<br/>nginx en el 80"]
  end
  INT --- WAN
  PROF --- WAN
  WIFI --- E37
  WAN --- E33
  E38 --- DEV
  E39 --- LEIA
  classDef router fill:#1F3864,color:#fff,stroke:#1F3864
  classDef lan fill:#DCFCE7,stroke:#14532d,color:#14532d
  classDef dmz fill:#DBEAFE,stroke:#1e3a5f,color:#1e3a5f
  classDef ext fill:#F3F4F6,stroke:#6B7280,color:#111
  class E33,E37,E38,E39 router
  class DEV lan
  class LEIA dmz
  class PROF,WAN,WIFI,INT ext
  classDef rt fill:#FFFFFF,stroke:#1F3864,stroke-width:3px,color:#1F3864,font-weight:bold
  class RT rt
  style LAN fill:#F0FDF4,stroke:#14532d
  style DMZ fill:#EFF6FF,stroke:#1e3a5f
  style R fill:#E8EEF8,stroke:#1F3864
```

!!! tip "Cómo leer el mapa"
    Cada caja azul oscura es una **pata** (tarjeta de red) de chewie. Cada pata está enchufada a una red distinta, igual que un portero que tiene una puerta a la calle, otra a la oficina y otra al escaparate.

## Las tres máquinas

| Máquina | Dónde está | IP | Qué hace |
|---|---|---|---|
| **chewie-lenka** | En medio de todo | ens33 WAN · ens37 Wi-Fi · ens38 `192.168.10.1` · ens39 `192.168.11.1` | Router y cortafuegos con `iptables` |
| **devops-lenka** | LAN (oficina) | `192.168.10.2` | Docker con una web nginx (puertos 8888 y 80) |
| **leia-lenka** | DMZ (escaparate) | `192.168.11.2` | Servidor web nginx (puerto 80) |

## Qué vas a encontrar aquí

1. [La red en VMware](01-red.md): cómo se conectan las máquinas.
2. [El router](02-router.md): qué hace `router.sh` y por qué.
3. [Grabar el tráfico](03-tcpdump-wireshark.md): tcpdump y Wireshark.
4. [Ver el tráfico en directo](04-iptraf.md): iptraf-ng.
5. [¿Por dónde sale?](05-traceroute.md): traceroute.
6. [Pedir y devolver una IP](06-dhcp.md): DHCP.
7. [Bonjour y APIPA](07-bonjour-apipa.md).
8. [¿Llego a internet? ¿A qué velocidad?](08-curl.md): curl.
9. [Nombres e IPs](09-dig.md): dig.
10. [Balanceador 75/25](10-balanceador.md).
11. [Limitar a 1 Mbit/s](11-limite.md): hashlimit.
12. [Dos salidas a internet](12-dos-wan.md): dos WAN.
13. [Reglas que se ponen solas](13-al-arrancar.md): pre-up y post-down.
14. [Problemas y soluciones](14-problemas.md), [Archivos de la entrega](15-entrega.md) y [Glosario](glosario.md).

!!! info "Leyenda de los comandos"
    Encima de cada comando pone **en qué máquina** se escribe: 🖥️ **PC** (PowerShell de Windows), 🛡️ **chewie**, 💼 **devops**, 🪟 **leia**.
