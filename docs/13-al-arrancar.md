# 13. Reglas que se ponen solas: pre-up y post-down

!!! abstract "En una frase"
    En vez de que un script ponga las reglas, las pone **el propio sistema de red** al encender o apagar las tarjetas. Ejemplo: **chewie no puede hacer ping a devops**.

!!! tip "Analogía"
    Un **conserje**: cada vez que se abre una puerta comprueba que el cartel «prohibido el ping a devops» esté puesto, y solo lo quita cuando se cierra la **última** puerta.

## A · La forma sencilla: dentro de `interfaces`

Dos líneas en el bloque de ens37:

```
    pre-up    iptables -A OUTPUT -p icmp --icmp-type echo-request -d 192.168.10.2 -j DROP
    post-down iptables -D OUTPUT -p icmp --icmp-type echo-request -d 192.168.10.2 -j DROP
```

=== "ifup ens37 → aparece"
    ![pre-up](img/63_preup.png)

=== "ifdown ens37 → desaparece"
    ![post-down](img/64_postdown.png)

Funciona, pero va atada a **una** tarjeta. Por eso se pasa a la forma «estilo Debian».

## B · Estilo Debian: scripts para TODAS las tarjetas

| Script | Carpeta | Qué hace |
|---|---|---|
| [block-ping](archivos/ej2.10/block-ping) | `/etc/network/if-pre-up.d/` | Antes de levantar **cualquier** tarjeta: si la regla no está, la pone |
| [unblock-ping](archivos/ej2.10/unblock-ping) | `/etc/network/if-post-down.d/` | Después de bajar una: solo si **no queda ninguna** levantada, la quita |

```bash
sudo chmod +x /etc/network/if-pre-up.d/block-ping /etc/network/if-post-down.d/unblock-ping
```

!!! warning "Sin la x no hacen nada"
    Debian **se salta en silencio** los scripts sin permiso de ejecución.

```mermaid
flowchart LR
  A["ifdown de una tarjeta"] --> B["unblock-ping<br/>cuenta tarjetas UP<br/>(sin lo)"]
  B --> C{"¿quedan 0?"}
  C -->|"no (quedan otras)"| D["la regla SE QUEDA<br/>ping sigue bloqueado"]
  C -->|"sí (era la última)"| E["iptables -D OUTPUT …<br/>+ logger"]
  classDef a fill:#DBEAFE,stroke:#1e3a5f,color:#111
  classDef b fill:#FEE2E2,stroke:#7f1d1d,color:#111
  class D a
  class E b
```

=== "ifup: la pone"
    ![journal](img/65_journal.png)

=== "ifdown de una: se queda"
    ![sigue](img/66_ifdown_sigue.png)

## C · Al arrancar, ¿ya están?

Había una trampa: la red se levanta, `block-ping` pone la regla… y luego **router.sh vaciaba OUTPUT** y se la comía. Arreglo en router.sh:

```bash
# iptables -F OUTPUT     ← ya no se vacía
iptables -C OUTPUT -d "$LEIA" -p icmp --icmp-type echo-request -j DROP 2>/dev/null \
  || iptables -A OUTPUT -d "$LEIA" -p icmp --icmp-type echo-request -j DROP
```

`-C` = «¿existe ya?» · `||` = «si no, añádela». Así no se duplica.

```mermaid
flowchart TB
  subgraph F1[" "]
    direction LR
    A["Arranca chewie"] --> B["networking:<br/>ifup ens33, ens37,<br/>ens38, ens39"] --> C{"block-ping<br/>(una vez por tarjeta)<br/>¿existe la regla?"}
    C -->|"no (1ª tarjeta)"| D["iptables -A OUTPUT<br/>-d 192.168.10.2 -j DROP<br/>+ logger"]
    C -->|"sí (las demás)"| E["no hace nada"]
  end
  subgraph F2[" "]
    direction LR
    F["router.service<br/>ejecuta router.sh"] --> G["router.sh ya NO vacía OUTPUT<br/>y añade la de leia con -C ||"] --> H["OUTPUT: DevOps + leia<br/>ping bloqueado ✔"]
  end
  D --> F
  E --> F
  style F1 fill:#FFFFFF,stroke:#FFFFFF
  style F2 fill:#FFFFFF,stroke:#FFFFFF
  classDef ok fill:#DCFCE7,stroke:#14532d,color:#111
  class H ok
```

=== "Tras reiniciar"
    ![reboot](img/67_reboot.png)

=== "Ping bloqueado + 2 WAN"
    ![ping](img/68_ping_bloqueado.png)

Primero la de **devops** (la pone block-ping) y después la de **leia** (router.sh). ✅ No son volátiles.
