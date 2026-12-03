# 6. Pedir y devolver una IP: DHCP

!!! abstract "En una frase"
    **DHCP** es el servicio que reparte IPs automáticamente. `dhclient` es el programa que la **pide** y la **devuelve**.

!!! tip "Analogía"
    El servidor DHCP es la **recepción de un hotel**: llegas, pides habitación, te dan una llave (IP) durante un tiempo (*lease*) y al irte la devuelves.

Se hace en **ens37** (la pata de la Wi-Fi), la única que tiene un servidor DHCP al otro lado.

```mermaid
flowchart TB
  subgraph F1[" "]
    direction LR
    A["1. Sin dhclient"] -->|"find + apt install"| B["2. ens37 IP fija<br/>192.168.58.148"] -->|"ip addr flush"| C["3. ens37 sin IP"] -->|"dhclient -v"| D["4. IP por DHCP<br/>192.168.8.195"]
  end
  subgraph F2[" "]
    direction LR
    E["5. Liberada<br/>(dhclient -r)"] -->|"interfaces: inet dhcp<br/>ifdown / ifup"| F["6. DHCP permanente<br/>192.168.8.195"] -->|"cp interfaces.casa<br/>ifdown / ifup"| G["7. Vuelta a IP fija<br/>192.168.58.148"]
  end
  D --> E
  style F1 fill:#FFFFFF,stroke:#FFFFFF
  style F2 fill:#FFFFFF,stroke:#FFFFFF
```

## 1 · Buscar el programa con find

🛡️ **chewie**

```bash
sudo find / -name "dhclient*" -type f 2>/dev/null
```

![find](img/27_find_dhclient.png)

Solo sale el autocompletado: **el programa no está** (Debian 13 ya no lo trae). Se instala:

```bash
sudo apt install -y isc-dhcp-client
```

## 2 · Quitar la IP (flush)

```bash
sudo ip addr flush dev ens37
```

La tarjeta sigue encendida, pero **vacía**.

## 3 · Pedir IP

```bash
sudo dhclient -v ens37
```

![DORA](img/32_dhclient_dora.png)

```mermaid
sequenceDiagram
  autonumber
  participant C as chewie-lenka (ens37)<br/>sin IP · MAC 00:0c:29:5d:ef:76
  participant S as Servidor DHCP<br/>router de casa 192.168.8.1
  C->>S: DHCPDISCOVER (a 255.255.255.255:67)<br/>"¿hay algún servidor DHCP?"
  S-->>C: DHCPOFFER 192.168.8.195<br/>"te ofrezco esta IP"
  C->>S: DHCPREQUEST 192.168.8.195<br/>"la acepto"
  S-->>C: DHCPACK 192.168.8.195<br/>"es tuya durante el lease"
  Note over C: bound to 192.168.8.195<br/>(+ puerta de enlace y DNS)
  C->>S: DHCPRELEASE 192.168.8.195<br/>(dhclient -r: la devuelve)
```

| Paso | Mensaje | Traducción |
|---|---|---|
| **D**iscover | `DHCPDISCOVER` | «¿Hay algún servidor DHCP?» (a gritos, a todos) |
| **O**ffer | `DHCPOFFER` | «Te ofrezco la 192.168.8.195» |
| **R**equest | `DHCPREQUEST` | «Vale, la quiero» |
| **A**ck | `DHCPACK` | «Es tuya» |

Truco para acordarse: **DORA** 🗺️.

## 4 · Devolverla

```bash
sudo dhclient -r -v ens37
```

![release](img/34_dhclient_release.png)

## 5 · Hacerlo permanente

En `/etc/network/interfaces` se cambia `iface ens37 inet static` por `iface ens37 inet dhcp`, y luego `ifdown ens37` / `ifup ens37`. Al subir, la tarjeta llama sola a dhclient.

!!! warning "Efecto secundario"
    DHCP no solo da la IP: también da **puerta de enlace y DNS**. dhclient cambió `/etc/resolv.conf` y hubo que volver a poner `nameserver 8.8.8.8`.
