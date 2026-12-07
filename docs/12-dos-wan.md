# 12. Dos salidas a internet (dos WAN)

!!! abstract "En una frase"
    chewie tiene **dos tarjetas hacia internet**, como si tuviera dos compañías. La LAN sale siempre por una, y todo lo demás se reparte **75 % / 25 %**.

```mermaid
flowchart TB
  INT(("Internet"))
  RT["Router del aula / casa<br/>192.168.58.1"]
  INT --- RT
  RT ---|"WAN 1 · VMnet0 · cable<br/>ens33 192.168.58.147"| CH
  RT ---|"WAN 2 · VMnet1 · wifi<br/>ens37 192.168.58.148"| CH
  CH["chewie-lenka<br/>router Linux"]
  CH ---|"ens38 192.168.10.1<br/>LAN · VMnet10"| DV["devops-lenka<br/>192.168.10.2"]
  CH ---|"ens39 192.168.11.1<br/>DMZ · VMnet11"| LE["leia-lenka<br/>192.168.11.2"]
  classDef r fill:#DBEAFE,stroke:#1e3a5f,color:#111
  classDef l fill:#DCFCE7,stroke:#14532d,color:#111
  classDef d fill:#FEF3C7,stroke:#78350f,color:#111
  class CH,RT r
  class DV l
  class LE d
```

| Qué tráfico | Sale por | Con qué |
|---|---|---|
| De la **LAN** (devops) | Siempre **ens33** | `ip rule` → tabla **t10** |
| **Todo lo demás** (leia, el propio chewie) | **75 % ens37 · 25 % ens33** | Ruta por defecto con **dos salidas** |

!!! warning "No es lo mismo que el balanceador del 10"
    El [balanceador](10-balanceador.md) reparte lo que **entra** (con iptables). Este reparte lo que **sale**, y lo hace la **tabla de rutas**: es elegir carretera.

## 1 · Una tabla de rutas nueva: t10

Linux puede tener **varios mapas de carreteras**. El normal se llama `main`. Se crea otro, el **t10**:

🛡️ **chewie**

```bash
echo "10 t10" | sudo tee /etc/iproute2/rt_tables.d/t10.conf
sudo sysctl -w net.ipv4.conf.all.arp_announce=2       # cada tarjeta pregunta con su propia IP
sudo ip route add default via 192.168.58.1 dev ens33 table t10
sudo ip route add 192.168.11.0/24 dev ens39 table t10  # para que devops siga llegando a leia
```

## 2 · La LAN usa ese mapa

```bash
sudo ip rule add from 192.168.10.0/24 lookup t10 priority 1000
```

![ip rule](img/57_ip_rule.png)

Las reglas se miran **de menor a mayor número**: la 1000 va antes que la de `main` (32766), así que la LAN **nunca** llega al mapa normal.

## 3 · El resto, 75 / 25

```bash
sudo ip route replace default scope global \
   nexthop via 192.168.58.1 dev ens37 weight 3 \
   nexthop via 192.168.58.1 dev ens33 weight 1
```

![multipath](img/58_multipath.png)

Peso **3** y peso **1**: de cada 4 conexiones, 3 por ens37 y 1 por ens33.

```mermaid
flowchart TB
  P["Paquete que sale<br/>a internet"] --> R{"ip rule<br/>(se leen por prioridad)"}
  R -->|"prioridad 1000<br/>from 192.168.10.0/24"| T10["tabla t10<br/>default via ens33"]
  R -->|"fwmark 2 o<br/>from 192.168.58.148"| T100["tabla 100<br/>default via ens37"]
  R -->|"el resto"| M["tabla main<br/>default multipath"]
  M -->|"weight 3 → 75 %"| E37["ens37 · WAN 2"]
  M -->|"weight 1 → 25 %"| E33["ens33 · WAN 1"]
  T10 --> E33
  T100 --> E37
  classDef a fill:#DBEAFE,stroke:#1e3a5f,color:#111
  classDef b fill:#DCFCE7,stroke:#14532d,color:#111
  classDef c fill:#FEF3C7,stroke:#78350f,color:#111
  class T10 b
  class T100 c
  class M a
```

## 4 · Pruebas

=== "Simulación"
    `ip route get` dice por dónde **saldría** un paquete, sin mandarlo. 40 veces:

    ![DMZ](img/59_reparto_dmz.png)
    ![LAN](img/60_reparto_lan.png)

    leia: **31 / 9** (≈ 75/25) · devops: **40 / 0** (siempre ens33) ✅

=== "Tráfico de verdad"
    leia y devops abren 12 webs y se miran los **contadores de NAT** (cada regla es una tarjeta):

    ![contadores](img/61_contadores_nat.png)

    devops: **36 por ens33** · leia: **34 por ens37 y 2 por ens33** ✅

!!! info "¿Por qué no sale exacto 75/25?"
    Linux reparte por **conexión**, no paquete a paquete: todos los paquetes de una conversación van por la misma carretera. Con pocas conexiones el reparto baila; con muchas se acerca al 75/25.

## 5 · Los sustos (y cómo se arreglaron)

| Lo que pasó | Por qué | Arreglo |
|---|---|---|
| En casa, el 75 % iba a una carretera cortada | La wifi del PC no estaba conectada y Linux **no comprueba** si una salida funciona | router.sh hace `ping` a 8.8.8.8 por ens37 antes de activar el reparto (hasta 10 intentos) |
| Desde el PC no se llegaba a la .147 por wifi | `arp_ignore=1` | Volver a `0` |
| SSH a leia por la wifi fallaba | La tabla 100 (wifi) no sabía llegar a la LAN ni a la DMZ | Añadirle esas dos rutas |

![balanceo automático](img/62_balanceo_auto.png)

📥 [router.sh](archivos/ej2.9/router.sh) · [interfaces.aula](archivos/ej2.9/interfaces.aula) · [t10.conf](archivos/ej2.9/t10.conf)
