# 10. Balanceador de carga 75 % / 25 %

!!! abstract "En una frase"
    Las visitas al **puerto 80 de chewie** se reparten al azar: **3 de cada 4 a leia** y **1 de cada 4 a devops**.

!!! tip "Analogía"
    El portero tiene una **moneda trucada**. A cada visita la lanza: el 75 % de las veces la manda al escaparate (leia) y el 25 % a la oficina (devops). El visitante no sabe a cuál ha ido.

```mermaid
flowchart LR
  PC["Cliente de fuera<br/>http://IP_chewie:80"] --> R1{"PREROUTING<br/>regla 5: statistic<br/>probability 0.75"}
  R1 -->|"75 %"| L["leia-lenka<br/>192.168.11.2:80<br/>nginx (página azul)"]
  R1 -->|"25 % (no coincide)"| R2["regla 6<br/>DNAT sin condición"]
  R2 --> D["devops-lenka<br/>192.168.10.2:80<br/>contenedor nginx (página verde)"]
  classDef l fill:#DBEAFE,stroke:#1e3a5f,color:#111
  classDef d fill:#DCFCE7,stroke:#14532d,color:#111
  class L l
  class D d
```

## 1 · Los dos servidores en el puerto 80

leia ya escuchaba en el 80. En devops se añade el 80 al Docker:

💼 **devops** · [compose.yaml](archivos/ej2.4/compose.yaml)

```yaml
    ports:
      - "8888:80"
      - "80:80"
```

```bash
cd ~/web && sudo docker-compose up -d
```

## 2 · Las dos reglas

🛡️ **chewie**

```bash
# Regla 1: el 75 % a leia
sudo iptables -t nat -A PREROUTING -m addrtype --dst-type LOCAL -p tcp --dport 80 \
  -m statistic --mode random --probability 0.75 \
  -j DNAT --to-destination 192.168.11.2:80

# Regla 2: lo que sobra (25 %) a devops
sudo iptables -t nat -A PREROUTING -m addrtype --dst-type LOCAL -p tcp --dport 80 \
  -j DNAT --to-destination 192.168.10.2:80
```

!!! warning "El orden importa"
    iptables lee **de arriba abajo** y se queda con la primera regla que encaja. Si la regla sin moneda fuera la primera, se quedaría con el **100 %**.

![reglas](img/09_prerouting_6_reglas.png)

## 3 · La prueba

🖥️ **PC** (las pruebas **desde fuera**: PREROUTING no ve el tráfico que nace en el propio chewie)

```powershell
1..40 | ForEach-Object { (curl.exe -s http://192.168.50.10 | Select-String "<h1>").Line } | Group-Object | Select-Object Count, Name
```

![reparto](img/10_reparto_40.png)

**34 a leia y 6 a devops.** No es exactamente 30/10 porque es al azar, como tirar una moneda 40 veces. Con más visitas se acerca al 75/25.

## 4 · Que no se pierda

Las reglas están en **router.sh** (sección 5b) y el servicio `router.service` lo ejecuta en cada arranque. 📥 [router.sh](archivos/ej2.7/router.sh). Copia de todas las reglas: `sudo iptables-save > reglas_iptables.txt`.
