# 2. El router: qué hace `router.sh`

!!! abstract "En una frase"
    Un script que le dice a Linux: «deja pasar paquetes de una red a otra (**forward**), cambia direcciones cuando haga falta (**NAT**) y bloquea lo que no quiero (**DROP**)».

## Cómo viaja un paquete por dentro de chewie

```mermaid
flowchart TB
  subgraph F1[" 1. Entrada "]
    direction LR
    IN["Paquete entra<br/>por una tarjeta"] --> PRE["PREROUTING (tabla nat)<br/>DNAT: cambia el DESTINO"] --> RT{"¿Es para<br/>chewie?"}
  end
  subgraph F2[" 2. Camino según el destino "]
    direction LR
    INP["INPUT<br/>SSH al router :22"] --> LOC["Proceso local<br/>sshd"] --> OUT["OUTPUT<br/>DROP ping a leia"]
    FWD["FORWARD (ip_forward=1)<br/>DROP ping a leia"]
  end
  subgraph F3[" 3. Salida "]
    direction LR
    POST["POSTROUTING (tabla nat)<br/>SNAT / MASQUERADE: cambia el ORIGEN"] --> SAL["Paquete sale<br/>por otra tarjeta"]
  end
  RT -->|"sí: va a INPUT"| INP
  RT -->|"no: va a FORWARD"| FWD
  FWD -->|"desde FORWARD"| POST
  OUT -->|"desde OUTPUT"| POST
  classDef nat fill:#FDE68A,stroke:#92400E,color:#111
  classDef filt fill:#DBEAFE,stroke:#1e3a5f,color:#111
  class PRE,POST nat
  class INP,FWD,OUT filt
  style F1 fill:#F8FAFC,stroke:#94A3B8
  style F2 fill:#F8FAFC,stroke:#94A3B8
  style F3 fill:#F8FAFC,stroke:#94A3B8
```

!!! tip "Analogía"
    Las **cadenas** de iptables son los **controles de un aeropuerto**: PREROUTING es la puerta de llegada (ahí se cambia el destino del billete), FORWARD es el pasillo de conexiones (gente que solo está de paso), INPUT es salir a la ciudad (el tráfico para el propio chewie) y POSTROUTING es la puerta de embarque (ahí se cambia el remitente).

## 1. Abrir puertos hacia dentro (DNAT)

Desde fuera solo se ve chewie. Cada **puerto** de chewie lleva a un servidor distinto:

```mermaid
flowchart LR
  PC["PC de fuera<br/>destino: IP WAN de chewie"]
  subgraph CH["chewie-lenka - PREROUTING (DNAT)"]
    P22["puerto 22"]
    P2222["puerto 2222"]
    P2200["puerto 2200"]
    P8880["puerto 8880"]
    P8888["puerto 8888"]
  end
  CHW["chewie-lenka<br/>SSH propio :22"]
  DEV["devops-lenka 192.168.10.2"]
  LEIA["leia-lenka 192.168.11.2"]
  PC --> P22 & P2222 & P2200 & P8880 & P8888
  P22 -->|sin cambio| CHW
  P2222 -->|"a 192.168.10.2:22 (SSH)"| DEV
  P8888 -->|"a 192.168.10.2:8888 (web Docker)"| DEV
  P2200 -->|"a 192.168.11.2:22 (SSH)"| LEIA
  P8880 -->|"a 192.168.11.2:80 (web nginx)"| LEIA
  style CH fill:#E8EEF8,stroke:#1F3864
```

| Llamas a chewie en el puerto… | Te lleva a… |
|---|---|
| `22` | SSH del propio chewie |
| `2222` | SSH de devops |
| `2200` | SSH de leia |
| `8880` | Web de leia (puerto 80) |
| `8888` | Web de devops (Docker) |

**DNAT** = *Destination NAT* = cambiar la **dirección de destino** del paquete. Como un recepcionista que recibe una carta «para el edificio, puerta 8880» y la reenvía a «leia, puerta 80».

![curl 8880](img/17_curl_8880.png)

## 2. Salir a internet (SNAT y MASQUERADE)

Las IP 192.168.10.x y 192.168.11.x son privadas: internet no sabe volver a ellas. Al salir, chewie **pone su propia IP como remitente**:

```mermaid
flowchart LR
  DEV["devops-lenka<br/>origen 192.168.10.2"]
  LEIA["leia-lenka<br/>origen 192.168.11.2"]
  subgraph CH["chewie-lenka - POSTROUTING"]
    SNAT["SNAT (LAN)<br/>origen pasa a ser la IP fija de la WAN"]
    MASQ["MASQUERADE (DMZ)<br/>origen pasa a ser la IP actual de ens33"]
  end
  INT(("Internet<br/>solo ve la IP de chewie"))
  DEV --> SNAT --> INT
  LEIA --> MASQ --> INT
  INT -. respuesta .-> CH
  style CH fill:#E8EEF8,stroke:#1F3864
```

| | SNAT | MASQUERADE |
|---|---|---|
| Qué pone de origen | Una IP fija que escribes tú | La IP que tenga la tarjeta en ese momento |
| Cuándo usarlo | La IP de la WAN no cambia | La IP puede cambiar (DHCP) |
| En la práctica | LAN | DMZ |

## 3. Bloquear el ping a leia

![ping bloqueado](img/15_ping_leia_bloqueado.png)

Se descartan (**DROP**) los `echo-request` (el «¿estás ahí?» del ping) que van a leia. La web sigue funcionando: solo se bloquea el ping.

## 4. Que no se borre al reiniciar

Las reglas de iptables viven en memoria: al apagar, desaparecen. Un **servicio de systemd** ejecuta el script en cada arranque.

![router.service](img/21_router_service.png)

!!! tip "Analogía"
    El script es la **receta** y el servicio es la **alarma** que cada mañana dice «¡haz la receta!».

📥 Descargas: [router.sh](archivos/ej2.2/router.sh) · [router.service](archivos/ej2.2/router.service)

## El resultado

=== "Web de leia (DMZ)"
    ![web leia](img/19_web_leia_navegador.png)

=== "Web de devops (LAN, Docker)"
    ![web devops](img/20_web_devops_navegador.png)
