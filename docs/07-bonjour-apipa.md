# 7. Bonjour y APIPA

!!! abstract "En una frase"
    **APIPA** te da una **dirección** cuando no hay DHCP, y **Bonjour** te da **nombres** cuando no hay DNS. Juntos forman **Zeroconf**: una red que funciona sin ningún servidor.

```mermaid
flowchart TB
  A["Equipo arranca en una red<br/>y pide IP por DHCP"] --> B{"¿Responde un<br/>servidor DHCP?"}
  B -->|sí| C["IP normal de la red<br/>(ej. 192.168.8.195)"]
  B -->|no| D["APIPA<br/>se autoasigna 169.254.x.y<br/>(comprueba con ARP que nadie la use)"]
  D --> E["Puede hablar con otros equipos<br/>de 169.254.0.0/16 en la misma red local,<br/>pero no sale a internet"]
  E --> F["Bonjour / mDNS (224.0.0.251:5353)<br/>da NOMBRES sin servidor DNS:<br/>impresora.local, equipo.local"]
  F --> G["Zeroconf: red funcionando<br/>sin DHCP ni DNS"]
  classDef z fill:#FDE68A,stroke:#92400E,color:#111
  class D,F,G z
```

| | APIPA | Bonjour (mDNS) |
|---|---|---|
| Resuelve | ¿Qué **IP** tengo? | ¿Cómo se **llama** cada equipo? |
| Cómo | Se pone sola una **169.254.x.y** al azar y comprueba que nadie la usa | Pregunta a todos por **224.0.0.251**, puerto **5353** |
| Ejemplo | Dos portátiles unidos por un cable, sin router | `impresora.local` |
| En Linux | `avahi-autoipd` | `avahi-daemon` |

!!! tip "Analogía"
    Una fiesta **sin organizador**. APIPA: cada uno se cuelga un número al azar, comprobando antes que nadie lo lleve. Bonjour: gritas «¿quién es la impresora?» y la impresora levanta la mano.

!!! warning "Truco de examen"
    Si en una red con DHCP ves una **169.254.x.x** en `ipconfig`, significa que el equipo **no ha conseguido hablar con el servidor DHCP**.
