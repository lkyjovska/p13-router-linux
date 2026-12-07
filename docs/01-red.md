# 1. La red en VMware

!!! abstract "En una frase"
    Cada máquina virtual tiene tarjetas de red, y cada tarjeta se enchufa a una **red virtual** de VMware (VMnet). Es como tener varios switches de mentira dentro del PC.

## Las redes virtuales

| Red de VMware | Tipo | Para qué |
|---|---|---|
| **VMnet8** | NAT | WAN de chewie **en casa**: sale a internet a través del PC |
| **VMnet0** | Puente (cable) | WAN de chewie **en el aula**: como si chewie estuviera enchufada al cable de clase |
| **VMnet1** | Puente (Wi-Fi) | Segunda pata externa (ens37, la .148) |
| **VMnet10** | Privada, sin DHCP | **LAN**: chewie y devops |
| **VMnet11** | Privada, sin DHCP | **DMZ**: chewie y leia |

!!! warning "Sin DHCP en VMnet10 y VMnet11"
    Todas las máquinas de dentro llevan **IP fija**. Si VMware repartiera IPs por su cuenta, se pelearía con las nuestras.

## Las 4 patas de chewie

![chewie con 4 patas](img/05_chewie_4_patas.png)

`ip -br a` enseña una línea por tarjeta: nombre, estado (UP = encendida) e IP.

## Casa y aula: lo único que cambia

En casa y en el aula todo es igual **menos la WAN** (ens33). Por eso hay dos archivos de red guardados y se copia el que toca:

```mermaid
flowchart LR
  A["Enchufar el cable<br/>de red al portátil"] --> B["VMware: VMnet0<br/>en puente a Ethernet"]
  B --> C["chewie: adaptador 1<br/>pasa de NAT a VMnet0"]
  C --> D["cp interfaces.aula<br/>interfaces"]
  D --> E["sudo reboot"]
  E --> F["sudo ~/router.sh"]
  F --> G["Pruebas contra<br/>192.168.58.147"]
```

🛡️ **chewie** (en el aula):

```bash
sudo cp /etc/network/interfaces.aula /etc/network/interfaces
sudo reboot
```

!!! tip "Analogía"
    Es como tener dos cargadores de móvil, uno para casa y otro para el trabajo: el móvil (chewie) es el mismo, solo cambias lo que enchufas a la pared.

Puedes ver el archivo del aula aquí: [interfaces.aula](archivos/ej2.2/interfaces.aula).
