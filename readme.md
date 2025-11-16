Rendu :Rabeh Ines
Image réseau traité :
                172.28.5.0
               -------------
              | bgp-peering |
               -------------
     172.28.5.2|            |172.28.5.3
           -----------      -----------   
          | Left-bird |    |right-bird |
          | LAN @:    |    |LAN @:     |
          | 172.28.1.2|    |172.28.2.3 |
           -----------      -----------



left bird :@réseau LAN 172.28.1.0/24, AS BGP local: 65001
right_bird :@réseau LAN 172.28.2.0/24, AS BCP local: 65002
@ réseau BGP : 172.28.5.0/24 GW 172.28.5.254
Ce que permet BGP :  Échanger des routes entre routeurs (découvrir automatiquement les sous-réseaux distants).  
étqblire la topologi L2/L3 : les LAN privé restent isolés (bridges séparés), seul le peering échange les routes.  


## Commande utilisé d'installation :
Installation des pré-requis et explication des commandes:
La commande installe les certificats CA et curl ce sont des prérequis pour ajouter le déport Docker et télécharger sa clé GPG:
```
sudo apt install ca-certificates curl
```
Création du dossier qui stockera la clé GPG du dépot Docker avec les droits 0755:

```
sudo install -m 0755 -d /etc/apt/keyrings
```
Téléchargement de la clé GPG de Docker avec curl:
```
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
```
Changement des permissions avec la commande chmod pour rendre la clé lisible par apt sinon sa sera pas valider:

```
sudo chmod a+r /etc/apt/keyrings/docker.asc
```
La commande permettant l'ajout du dépot Docker signé avec la clé ajouté:

```
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] \
> https://download.docker.com/linux/ubuntu \
> $(. /etc/os-release && echo $UBUNTU_CODENAME) stable" | \
> sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
```
Commande permettant l'installation du moteur Docker , CLI , buildx et du plugin docker compose :
```
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin ```
Démarrage du service Docker 
```
Activation du service Docker au démarrage et le lancement immédiat :
```
sudo systemctl enable --now docker
```

## Configuration proxy via systemd:

Configuration via systemd ,définition d'un dossier pour les overrides :
```
ines@ines-HP-ProDesk-600-G6-Small-Form-Factor-PC:/etc/docker$ sudo mkdir -p /etc/systemd/system/docker.service.d
```
Définition des variables d'environnement du service dockerd :
```
ines@ines-HP-ProDesk-600-G6-Small-Form-Factor-PC:/etc/docker$ sudo tee /etc/systemd/system/docker.service.d/proxy.conf >/dev/null <<'EOF'
> [Service]
> Environment="HTTP_PROXY=http://proxy.univ-lille.fr:3128"
> Environment="HTTPS_PROXY=http://proxy.univ-lille.fr:3128"
> Environment="NO_PROXY=localhost,127.0.0.1,::1,*.univ-lille.fr,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16"
> EOF
```
Commande pour le recharge du config systemd et redémarrafe du Docker 
```
ines@ines-HP-ProDesk-600-G6-Small-Form-Factor-PC:/etc/docker$ sudo systemctl daemon-reload
ines@ines-HP-ProDesk-600-G6-Small-Form-Factor-PC:/etc/docker$ sudo systemctl restart docker
```

## Vérification d'installation :
Cette commande permet de confirmer que le service Docker est actif :
Active: active (running) 
```
ines@ines-HP-ProDesk-600-G6-Small-Form-Factor-PC:~$ systemctl status docker --no-pager
● docker.service - Docker Application Container Engine
     Loaded: loaded (/usr/lib/systemd/system/docker.service; enabled; preset: enabled)
     Active: active (running) since Mon 2025-11-03 14:07:52 CET; 11s ago
TriggeredBy: ● docker.socket
       Docs: https://docs.docker.com
   Main PID: 7607 (dockerd)
      Tasks: 17
     Memory: 23.5M (peak: 25.2M)
        CPU: 172ms
     CGroup: /system.slice/docker.service
             └─7607 /usr/bin/dockerd -H fd:// --containerd=/run/containerd/cont…
```
Vérification des versions du client Docker ainsi que du plugin Compose :
```
ines@ines-HP-ProDesk-600-G6-Small-Form-Factor-PC:~$ docker --version
Docker version 28.5.1, build e180ab8

ines@ines-HP-ProDesk-600-G6-Small-Form-Factor-PC:~$ docker compose version
Docker Compose version v2.40.3
```
La commande 'docker info'  permet le dignostique des soucis d'exécution de Docker comme : le cgroup ,drivers, les verision utilisé ,... ainsi que l'enviromment de l'hote; CPU, RAM, kernel
```
ines@ines-HP-ProDesk-600-G6-Small-Form-Factor-PC:/etc/docker$ sudo docker info 
Client: Docker Engine - Community
 Version:    28.5.1
 Context:    default
 Debug Mode: false
 Plugins:
  buildx: Docker Buildx (Docker Inc.)
    Version:  v0.29.1
    Path:     /usr/libexec/docker/cli-plugins/docker-buildx
  compose: Docker Compose (Docker Inc.)
    Version:  v2.40.3
    Path:     /usr/libexec/docker/cli-plugins/docker-compose

Server:
 Containers: 0
  Running: 0
  Paused: 0
  Stopped: 0
 Images: 0
 Server Version: 28.5.1
 Storage Driver: overlay2
  Backing Filesystem: extfs
  Supports d_type: true
  Using metacopy: false
  Native Overlay Diff: true
  userxattr: false
 Logging Driver: json-file
 Cgroup Driver: systemd
 Cgroup Version: 2
 Plugins:
  Volume: local
  Network: bridge host ipvlan macvlan null overlay
  Log: awslogs fluentd gcplogs gelf journald json-file local splunk syslog
 CDI spec directories:
  /etc/cdi
  /var/run/cdi
 Swarm: inactive
 Runtimes: runc io.containerd.runc.v2
 Default Runtime: runc
 Init Binary: docker-init
 containerd version: b98a3aace656320842a23f4a392a33f46af97866
 runc version: v1.3.0-0-g4ca628d1
 init version: de40ad0
 Security Options:
  apparmor
  seccomp
   Profile: builtin
  cgroupns
 Kernel Version: 6.8.0-51-generic
 Operating System: Ubuntu 24.04.1 LTS
 OSType: linux
 Architecture: x86_64
 CPUs: 12
 Total Memory: 31.12GiB
 Name: ines-HP-ProDesk-600-G6-Small-Form-Factor-PC
 ID: d2a34d9c-84e2-4faf-a0c9-2ca055368635
 Docker Root Dir: /var/lib/docker
 Debug Mode: false
 Experimental: false
 Insecure Registries:
  ::1/128
  127.0.0.0/8
 Live Restore Enabled: false
```
La commande 'docker run' permet la création et le démarrage d'un conteneur :
celle la permet la création et le démarrage d'une image minimale (alpine) 
Pull complete : retiré du Docker hub puisque cette image n'est pas présente en local
puis -it pour le mode intéractif + pseudo-TTY pour obtenir un shell
sh :c'est une commande à lancé dans le conteneur 
```
ines@ines-HP-ProDesk-600-G6-Small-Form-Factor-PC:/etc/docker$ sudo docker run -it alpine sh
Unable to find image 'alpine:latest' locally
latest: Pulling from library/alpine
2d35ebdb57d9: Pull complete 
Digest: sha256:4b7ce07002c69e8f3d704a9c5d6fd3053be500b7f1c69fc0d80990c2ad8dd412
Status: Downloaded newer image for alpine:latest
/ # 
```
L'option 'network=host' avec la commande docker run permet de le partage de la pile réseau avec l'hote et teste de la connectivité donc pas de NAT ni d'adresse IP isolé d'ou tous les ports ouverts dans le conteneur sont ouvert directement sur la machine hote , il aura moin d'isolation.

```
ines@ines-HP-ProDesk-600-G6-Small-Form-Factor-PC:/etc/docker$ sudo docker run -it --network=host alpine sh
/ #
```

## Configuration fichier topologie sans BGP:compose.yml 

Dans ce ficher yaml, déclare deux services left-bird et right-bird basé sur une image alpine pour les prémiers teste.
Chaque conteneur déclare deux réseaux , un reséau de peering commun 'bgp-peering' puis un réseau pour chaque conteneur ou chaqu'un est connecter à son LAN 'left-network' et 'right-network' faisant la simultation de fonctionnement des routeurs .

```
services: #liste les services
  left-bird:
    image: alpine:3.22
    command: ["sh","-c","sleep infinity"] #Comme l'image alpine n'a pas de process long pas donc le conteneur démarre et quitte ajoutant sleep infinity  permet de garder les conteneurs en vie 
    cap_add: #permet l'ajout de capacité au conteneur pour changer des routes ,envoyer des paquets permettant la limitation des permission 
      - NET_ADMIN #capability d'administration de réseau permettant la configuration de l'interface la gestions des adresses ,routes ,active le réseau dans le conteneur, manipuler firewall,NAT,pollicy routing dans le namespace du conteneur 
      #permettant ainsi la simulation des routeur et l'ajout des routes 
      - NET_BROADCAST #permet laa diffusion en broadcast ou ecouter ds multicast
      - NET_RAW #permet l'usage des commandes de test de connectiviter comme ping et tcpdump
    # https://docs.docker.com/reference/compose-file/services/#networks
    networks: #définition de 
      bgp-peering: réseau du conteneur et définition des adress IP
        ipv4_address: 172.28.5.2
      left-network:
        ipv4_address: 172.28.1.2
  right-bird:
    image: alpine:3.22
    cap_add:
      - NET_ADMIN
      - NET_BROADCAST
      - NET_RAW
    networks:
      bgp-peering: 
        ipv4_address: 172.28.5.3
      right-network:
        ipv4_address: 172.28.2.3
networks:
  # see https://docs.docker.com/reference/compose-file/networks/
  bgp-peering:
    driver: bridge
    ipam:
      config: 
        - subnet: 172.28.5.0/24
  #définition de deux réseau LAN isolé 
  left-network:
    driver: bridge
    ipam:
      config: 
        - subnet: 172.28.1.0/24
  right-network:
    driver: bridge
    ipam:
      config:
        - subnet: 172.28.2.0/24

```
Commande permettant la validation du syntaxe yaml :
```
ines@ines-VirtualBox:~/Bureau/rvn$ docker compose -f compose_alpine.yml config -q && echo "yml ok"
yml ok
```
Lancement du l'image avec alpine avec la commande run permettant la création des réseaux puis les conteneurs en arrière plan :
```
ines@ines-VirtualBox:~/Bureau/rvn$ sudo d
ocker compose -f compose_alpine.yml up -d
[+] Running 0/3
 ⠦ left-bird [⠀] 39.28kB / 3.802MB Pullin[+] Running 0/3d9 Pulling fs layer  1.7s 
 ⠧ left-bird [⣀]  1.13MB / 3.802MB Pullin[+] Running 1/3
[+] Running 0/3] 2.408MB / 3.802MB Pullin
 ⠏ left-bird [⣿] 2.408MB / 3.802MB Pullin[+] Running 0/3d9 Download complete 2.0s 
 ⠋ left-bird [⣿] 2.408MB / 3.802MB Pullin[+] Running 3/3
 ✔ left-bird Pulled                 5.1s 
   ✔ 2d35ebdb57d9 Pull complete     2.3s 
 ✔ right-bird Pulled                5.1s 
[+] Running 0/1
[+] Running 1/2right-network  Creating0.1
 ✔ Network rvn_right-network  Created0.1s[+] Running 1/2
 ✔ Network rvn_right-network  Created0.1s[+] Running 2/3
 ✔ Network rvn_right-network  Created0.1s  
[+] Running 3/5bgp-peering    Created0.1s
 ✔ Network rvn_right-network   Created0.1s  Network rvn_left-network   Creating0.1
 ✔ Network rvn_bgp-peering     Created0.1s 
[+] Running 3/5left-network    Created0.1
 ✔ Network rvn_right-network   Created0.1s  Container rvn-right-bird-1  Creating0.
 ✔ Network rvn_bgp-peering     Created0.1s  Container rvn-left-bird-1   Creating0.
[+] Running 3/5left-network    Created0.1
 ✔ Network rvn_right-network   Created0.1s  Container rvn-right-bird-1  Starting0.
 ✔ Network rvn_bgp-peering     Created0.1s  Container rvn-left-bird-1   Starting0.
[+] Running 3/5left-network    Created0.1
 ✔ Network rvn_right-network   Created0.1s  Container rvn-right-bird-1  Starting0.
 ✔ Network rvn_bgp-peering     Created0.1s  Container rvn-left-bird-1   Starting0.
[+] Running 3/5left-network    Created0.1
 ✔ Network rvn_right-network   Created0.1s  Container rvn-right-bird-1  Starting0.
 ✔ Network rvn_bgp-peering     Created0.1s  Container rvn-left-bird-1   Starting0.
[+] Running 3/5left-network    Created0.1
 ✔ Network rvn_right-network   Created0.1s  Container rvn-right-bird-1  Starting0.
 ✔ Network rvn_bgp-peering     Created0.1s  Container rvn-left-bird-1   Starting0.
[+] Running 3/5left-network    Created0.1
 ✔ Network rvn_right-network   Created0.1s  Container rvn-right-bird-1  Starting0.
 ✔ Network rvn_bgp-peering     Created0.1s  Container rvn-left-bird-1   Starting0.
[+] Running 3/5left-network    Created0.1
 ✔ Network rvn_right-network   Created0.1s  Container rvn-right-bird-1  Starting0.
 ✔ Network rvn_bgp-peering     Created0.1s  Container rvn-left-bird-1   Starting0.
[+] Running 5/5left-network    Created0.1
 ✔ Network rvn_right-network   Created0.1s  Container rvn-right-bird-1  Starting0.
 ✔ Network rvn_bgp-peering     Created0.1s  Container rvn-left-bird-1   Starting0.
 ✔ Network rvn_left-network    Created0.1s 
 ✔ Container rvn-right-bird-1  Started0.8s 
 ✔ Container rvn-left-bird-1   Started0.8s 
```
Pour les vérification cette commande permet de lister les services en cours :
```
ines@ines-VirtualBox:~/Bureau/rvn$ sudo docker compose -f compose_alpine.yml ps
NAME               IMAGE         COMMAND                  SERVICE      CREATED         STATUS         PORTS
rvn-left-bird-1    alpine:3.22   "sh -c 'sleep infini…"   left-bird    9 seconds ago   Up 9 seconds   
rvn-right-bird-1   alpine:3.22   "sh -c 'sleep infini…"   right-bird   9 seconds ago   Up 9 seconds 
```

Commande pour vérification des réseaux crée : 
```
ines@ines-VirtualBox:~/Bureau/rvn$ sudo docker network ls 
NETWORK ID     NAME                DRIVER    SCOPE
402ee0eeb3bb   bridge              bridge    local
922c2bb3bd09   host                host      local
19837c09d2bb   none                null      local
9b1ce350abad   rvn_bgp-peering     bridge    local
72d34d1af28b   rvn_left-network    bridge    local
974fa57f85ee   rvn_right-network   bridge    local
```
Les tests des conteneurs Right-bird/Left-bird :
Test du left-bird montre que le test de ping vers l'interface LAN right-bird échouent puisque les deux réseau sont isolé et sans BGP ou des routes statique le trafic ne sais pas passé par le peering :
du interface 172.28.5.2 vers 172.28.5.3 :ok ping passe car c'est le réseau commun 'bgp-peering'
vers 172.28.2.3 :ko réseau séparé
```
ines@ines-VirtualBox:~/Bureau/rvn$ sudo docker compose -f compose_alpine.yml exec left-bird sh 
/ # ip -4 addr
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN qlen 1000
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
2: eth0@if18: <BROADCAST,MULTICAST,UP,LOWER_UP,M-DOWN> mtu 1500 qdisc noqueue state UP 
    inet 172.28.5.2/24 brd 172.28.5.255 scope global eth0
       valid_lft forever preferred_lft forever
3: eth1@if20: <BROADCAST,MULTICAST,UP,LOWER_UP,M-DOWN> mtu 1500 qdisc noqueue state UP 
    inet 172.28.1.2/24 brd 172.28.1.255 scope global eth1
       valid_lft forever preferred_lft forever
/ # ip route
default via 172.28.5.1 dev eth0 
172.28.1.0/24 dev eth1 scope link  src 172.28.1.2 
172.28.5.0/24 dev eth0 scope link  src 172.28.5.2 
/ # ping 172.28.5.3
PING 172.28.5.3 (172.28.5.3): 56 data bytes
64 bytes from 172.28.5.3: seq=0 ttl=64 time=0.159 ms
64 bytes from 172.28.5.3: seq=1 ttl=64 time=0.082 ms
^C
--- 172.28.5.3 ping statistics ---
2 packets transmitted, 2 packets received, 0% packet loss
round-trip min/avg/max = 0.082/0.120/0.159 ms
/ # ip route
default via 172.28.5.1 dev eth0 
172.28.1.0/24 dev eth1 scope link  src 172.28.1.2 
172.28.5.0/24 dev eth0 scope link  src 172.28.5.2 
/ # ping 172.28.2.3
PING 172.28.2.3 (172.28.2.3): 56 data bytes
^C
--- 172.28.2.3 ping statistics ---
27 packets transmitted, 0 packets received, 100% packet loss
/ # 
```
de méme pour les test de right-bird les pings vers le réseau LAN du left-bird échouent et seul les pings vers le réseau commun passe puisque une route static vers le réseau est définia à voir par la commande 'ip route' :
```
/ # exit
ines@ines-VirtualBox:~/Bureau/rvn$ sudo docker compose -f compose_alpine.yml exec right-bird sh 
[sudo] Mot de passe de ines : 
/ # ip addr
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host 
       valid_lft forever preferred_lft forever
2: eth0@if17: <BROADCAST,MULTICAST,UP,LOWER_UP,M-DOWN> mtu 1500 qdisc noqueue state UP 
    link/ether c6:e2:1d:81:5f:18 brd ff:ff:ff:ff:ff:ff
    inet 172.28.5.3/24 brd 172.28.5.255 scope global eth0
       valid_lft forever preferred_lft forever
3: eth1@if19: <BROADCAST,MULTICAST,UP,LOWER_UP,M-DOWN> mtu 1500 qdisc noqueue state UP 
    link/ether de:74:d1:ab:df:cb brd ff:ff:ff:ff:ff:ff
    inet 172.28.2.3/24 brd 172.28.2.255 scope global eth1
       valid_lft forever preferred_lft forever
/ # ping 172.28.5.2
PING 172.28.5.2 (172.28.5.2): 56 data bytes
64 bytes from 172.28.5.2: seq=0 ttl=64 time=0.189 ms
64 bytes from 172.28.5.2: seq=1 ttl=64 time=0.159 ms
^C
--- 172.28.5.2 ping statistics ---
2 packets transmitted, 2 packets received, 0% packet loss
round-trip min/avg/max = 0.159/0.174/0.189 ms
/ # ping 172.28.1.2
PING 172.28.1.2 (172.28.1.2): 56 data bytes
^C
--- 172.28.1.2 ping statistics ---
2 packets transmitted, 0 packets received, 100% packet loss
/ # 
```
explication de la commande et son interprétation :
```
ines@ines-HP-ProDesk-600-G6-Small-Form-Factor-PC:/etc/docker$ sudo docker compose ps -a
NAME                                 IMAGE     COMMAND            SERVICE      CREATED          STATUS                      PORTS
docker-left-bird-1                   alpine    "sleep infinity"   left-bird    3 minutes ago    Up 3 minutes                
docker-right-bird-1                  alpine    "sleep infinity"   right-bird   3 minutes ago    Up 3 minutes                
docker-right-bird-run-6bd2438160e4   alpine    "/bin/sh"          right-bird   14 minutes ago   Exited (0) 14 minutes ago   
```
test de configuration left_bird : explication de la commande et ces interprétation :
```
ines@ines-HP-ProDesk-600-G6-Small-Form-Factor-PC:/etc/docker$ sudo docker compose exec left-bird  sh -lc "ip -4 addr; echo; ip route"
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN qlen 1000
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
2: eth0@if28: <BROADCAST,MULTICAST,UP,LOWER_UP,M-DOWN> mtu 1500 qdisc noqueue state UP 
    inet 172.28.5.2/24 brd 172.28.5.255 scope global eth0
       valid_lft forever preferred_lft forever
3: eth1@if30: <BROADCAST,MULTICAST,UP,LOWER_UP,M-DOWN> mtu 1500 qdisc noqueue state UP 
    inet 172.28.1.2/24 brd 172.28.1.255 scope global eth1
       valid_lft forever preferred_lft forever

default via 172.28.5.1 dev eth0 
172.28.1.0/24 dev eth1 scope link  src 172.28.1.2 
172.28.5.0/24 dev eth0 scope link  src 172.28.5.2 
ines@ines-HP-ProDesk-600-G6-Small-Form-Factor-PC:/etc/docker$ sudo docker compose exec right-bird sh
/ # ping 172.28.5.3
PING 172.28.5.3 (172.28.5.3): 56 data bytes
64 bytes from 172.28.5.3: seq=0 ttl=64 time=0.051 ms
64 bytes from 172.28.5.3: seq=1 ttl=64 time=0.098 ms
64 bytes from 172.28.5.3: seq=2 ttl=64 time=0.102 ms
^C
--- 172.28.5.3 ping statistics ---
3 packets transmitted, 3 packets received, 0% packet loss
round-trip min/avg/max = 0.051/0.083/0.102 ms
/ # exit
```
Cette commande et pour supprimer les conteneurs et réseaux du projet : 
```
ines@ines-HP-ProDesk-600-G6-Small-Form-Factor-PC:/etc/docker$ sudo docker compose down
[+] Running 5/5
 ✔ Container docker-right-bird-1  Remov...                                 0.0s 
 ✔ Container docker-left-bird-1   Remove...                               10.3s 
 ✔ Network docker_right-network   Remove...                                0.3s 
 ✔ Network docker_left-network    Removed                                  0.1s 
 ✔ Network docker_bgp-peering     Removed                                  0.4s 
```


## Création de Dockerfile ,constriction image Bird:

Build de l'image bird à partire d'un dockerfile :
cette image se base sur l'image alpine avec une définition des var du proxy à utilisé puis la définition de port à exposer par le conteneur: 
le port TCP 179 est un port spécifique pour le fonctionnement du protocole BGP permettant de constitue le canal par lequel les pairs BGP échangent des informations de routage d'ou sa dois étre ouvert.
puis pour CMD sa permet de dééfinir les commandes : -f pour lancé en avant plan puis -R pour recharge et la lecture de fichier /etc/bird/bird.conf
```
FROM alpine:3.22
ARG HTTP_PROXY
ARG HTTPS_PROXY
ARG NO_PROXY=localhost,127.0.0.1
ENV http_proxy="${HTTP_PROXY}" \
    https_proxy="${HTTPS_PROXY}" \
    no_proxy="${NO_PROXY}" \
    HTTP_PROXY="${HTTP_PROXY}" \
    HTTPS_PROXY="${HTTPS_PROXY}" \
    NO_PROXY="${NO_PROXY}"

RUN apk update && apk add bird bash
EXPOSE 179/tcp
CMD ["bird","-f","-R","-c","/etc/bird/bird.conf"]

```

Commande de build Dockerfile avec les argument '--build-arg' permet d'alimenté ARG du Dockerfile pendant le build :
donc si on met dans le fichier yml image: bird sans l'avoir buildé localement docker fais un pull d'une image dans le docker hub ou bird n'existe pas donc une erreur.
```
ines@ines-HP-ProDesk-600-G6-Small-Form-Factor-PC:/etc/docker$ sudo docker build   --build-arg HTTP_PROXY=http://proxy.univ-lille.fr:3128   --build-arg HTTPS_PROXY=http://proxy.univ-lille.fr:3128   --build-arg NO_PROXY="localhost,127.0.0.1,::1,*.univ-lille.fr" -t bird .
[+] Building 0.6s (6/6) FINISHED                                 docker:default
 => [internal] load build definition from Dockerfile                       0.0s
 => => transferring dockerfile: 414B                                       0.0s
 => [internal] load metadata for docker.io/library/alpine:3.22             0.6s
 => [internal] load .dockerignore                                          0.0s
 => => transferring context: 2B                                            0.0s
 => [1/2] FROM docker.io/library/alpine:3.22@sha256:4b7ce07002c69e8f3d704  0.0s
 => CACHED [2/2] RUN apk update && apk add bird bash                       0.0s
 => exporting to image                                                     0.0s
 => => exporting layers                                                    0.0s
 => => writing image sha256:c129b885e9e355ec746330dc192a1fe8ba815b89fa39a  0.0s
 => => naming to docker.io/library/bird                                    0.0s
```
Vérification du build image bird avec la commande docker images permettant de lister les images , leur tag, ID de chaque images ainsi que temp de creation et le size :
```
ines@ines-VirtualBox:~/Bureau/rvn$ sudo d
ocker images 
REPOSITORY    TAG       IMAGE ID       CREATED          SIZE
bird          latest    8ff614e36814   15 seconds ago   14.8MB
alpine        3.22      706db57fb206   5 weeks ago      8.32MB 
```
On peut pas supprimer une image utilisé par conteneur avec la commande docker rmi
```
ines@ines-VirtualBox:~/Bureau/rvn$ sudo docker rmi 8ff614e36814
Error response from daemon: conflict: unable to delete 8ff614e36814 (must be forced) - image is being used by stopped container d0870c30963b

```
Cette commande permet de forcer la supprission de l'image qui est utilisé par un conteneur meme s'il est arrété 
```
sudo docker rmi -f 8ff614e36814
```
Ou il faut trouvé les conteneurs crée depuis l'image bird avec cette commande :
```
ines@ines-VirtualBox:~/Bureau/rvn$ sudo docker ps -a -f ancestor=bird --format '{{.ID}}\t{{.Names}}'
ad423d935862    rvn-left-bird-1
d0870c30963b    rvn-right-bird-1
```
puis supprime les conteneur à partire de leurs id puis l'image: 
```
ines@ines-VirtualBox:~/Bureau/rvn$ sudo docker rm ad423d935862
ad423d935862
ines@ines-VirtualBox:~/Bureau/rvn$ sudo docker rm d0870c30963b
d0870c30963b
ines@ines-VirtualBox:~/Bureau/rvn$ sudo docker rmi 8ff614e36814
Untagged: bird:latest
Deleted: sha256:8ff614e36814808ff2a0771340f615949c4e22dd2f23df509d49d287e746bbc
```
Ou pour supprimer les images buildée localement par compose et supprimant aussi les volumes du projet avec cette commande :
```
ines@ines-VirtualBox:~/Bureau/rvn$ sudo docker compose down --rmi local --volumes
[+] Running 3/3
 ✔ Network rvn_left-network   Remov...                            0.5s 
 ✔ Network rvn_bgp-peering    Remove...                           0.2s 
 ✔ Network rvn_right-network  Remo...                             0.3s 

```
## Topologie avec BGP avec image Bird
Modification du fichier compose.yml pour l'utilisation de l'image bird:
```
services:
  left-bird:
    image: bird #utilisation de l'image bird ,builder par Dockerfile
    cap_add:
      - NET_ADMIN
      - NET_BROADCAST
      - NET_RAW
    # https://docs.docker.com/reference/compose-file/services/#networks
    networks:
      bgp-peering:
        ipv4_address: 172.28.5.2
      left-network:
        ipv4_address: 172.28.1.2
    volumes:
      - ./left-bird:/etc/bird #définition de volume par le bind-mount par la liaison entre le dossier local ./left-bird aavec /etc/bird dans le conteneur donc sa dois avoir sous /etc/bird un fichier de configuration bird.conf
  right-bird:
    image: bird
    cap_add:
      - NET_ADMIN
      - NET_BROADCAST
      - NET_RAW
    networks:
      bgp-peering: 
        ipv4_address: 172.28.5.3
      right-network:
        ipv4_address: 172.28.2.3
    volumes:
      - ./right-bird:/etc/bird
networks:
  # see https://docs.docker.com/reference/compose-file/networks/
  bgp-peering:
    driver: bridge
    ipam:
      config: 
        - subnet: 172.28.5.0/24
  left-network:
    driver: bridge
    ipam:
      config: 
        - subnet: 172.28.1.0/24
  right-network:
    driver: bridge
    ipam:
      config:
        - subnet: 172.28.2.0/24
```
Explication de fichier de configuration left-bird:
le bloc protocole permet d'activer des protocole coté kernel ou direct ou BGP 
protocole kernetl : permet le synchro des routes et le kernel d'ou l'install et l'expose des routes
protocole device :permet de surveiller des interfaces
protocole direct : permet d'annoncé les réseaux directement connecté :172.28.1.0/24 et 172.28.5.0/24
protocole BGP : permet d'ouvrire une  session BGP et de définir AS local, les voisins , politique d'import/export
```
protocol kernel{
        persist;
        scan time 20;
        ipv4{
                import all;
                export all;
        };
}

protocol device{
        scan time 20;
}

protocol direct{
        ipv4;
}

protocol bgp{
        local 172.28.5.2 as 65001;
        neighbor 172.28.5.3 as 65002;
        ipv4{
	        import all;
                export all;
        };
}
```
Les modifications du fichier pour right-bird:
```
protocol kernel{
        persist;
        scan time 20;
        ipv4{
	        import all;
                export all;
        };
}

protocol device{
        scan time 20;
}

protocol direct{
        ipv4;
}

protocol bgp{
        local 172.28.5.3 as 65002;
        neighbor 172.28.5.2 as 65001;
        ipv4{
	        import all;
                export all;
        };
}
```
Test 
```
ines@ines-VirtualBox:~/Bureau/rvn$ sudo docker compose -f compose.yml down
[+] Running 5/5
 ✔ Container rvn-right-bird-1  Removed       0.0s 
 ✔ Container rvn-left-bird-1   Removed       0.0s 
 ✔ Network rvn_bgp-peering     Removed       0.2s 
 ✔ Network rvn_left-network    Removed       0.4s 
 ✔ Network rvn_right-network   Removed       0.6s 
ines@ines-VirtualBox:~/Bureau/rvn$ sudo docker compose -f compose.yml up -d
[+] Running 5/5
 ✔ Network rvn_right-network   Created       0.1s 
 ✔ Network rvn_bgp-peering     Created       0.1s 
 ✔ Network rvn_left-network    Created       0.1s 
 ✔ Container rvn-left-bird-1   Started       0.5s 
 ✔ Container rvn-right-bird-1  Started       0.6s 
 ```
 Les 3 réseaux sont recréés (rvn_bgp-peering, rvn_left-network, rvn_right-network) et les 2 conteneurs (left_bird/right_bird) démarrent sans erreur;et deux conteneur routeurs tournent avec le port 179/TCP (BGP) exposé .
```
ines@ines-VirtualBox:~/Bureau/rvn$ sudo docker compose -f compose.yml ps
NAME               IMAGE     COMMAND                  SERVICE      CREATED         STATUS         PORTS
rvn-left-bird-1    bird      "bird -f -R -c /etc/…"   left-bird    5 seconds ago   Up 4 seconds   179/tcp
rvn-right-bird-1   bird      "bird -f -R -c /etc/…"   right-bird   5 seconds ago   Up 4 seconds   179/tcp
```
cette commande montre l'état des protocole bird et sa montre BGP established :la session BGP est montée entre 172.28.5.2 (AS65001) et 172.28.5.3 (AS65002).
device1 up : le conteneur voi les interfaces (eth0=peering, eth1=LAN).  
kernel1 up : synchro table de routage et noyau activée.  
direct1 up : les réseaux directement connectés peering+LAN sont annoncés.
```
ines@ines-VirtualBox:~/Bureau/rvn$ sudo docker compose -f compose.yml exec left-bird  birdc show protocols
BIRD 3.1.4 ready.
Name       Proto      Table      State  Since         Info
kernel1    Kernel     master4    up     14:49:47.181  
device1    Device     ---        up     14:49:47.181  
direct1    Direct     ---        up     14:49:47.181  
bgp1       BGP        ---        up     14:49:51.249  Established  

ines@ines-VirtualBox:~/Bureau/rvn$ sudo docker compose -f compose.yml exec right-bird birdc show protocols
BIRD 3.1.4 ready.
Name       Proto      Table      State  Since         Info
kernel1    Kernel     master4    up     14:49:47.254  
device1    Device     ---        up     14:49:47.254  
direct1    Direct     ---        up     14:49:47.254  
bgp1       BGP        ---        up     14:49:51.249  Established 
``` 
Table de routage :
Les lignes [direct1]* montre les réseaux directement connectés.  
Les lignes [bgp1]* montre les réseaux appris via BGP.  Le via 172.28.5.x montre le next-hop qui est le voisin BGP sur le réseau de peering.  
Les nombres (240) et (100) sont les métriques des préférences de chemin à prendre : plus c’est haut, plus c’est préféré pour direct.
```
ines@ines-VirtualBox:~/Bureau/rvn$ sudo docker compose -f compose.yml exec left-bird  birdc show route
BIRD 3.1.4 ready.
Table master4:
172.28.5.0/24        unicast [direct1 14:49:47.193] * (240)
        dev eth0
                     unicast [bgp1 14:49:51.290] (100) [AS65002i]
        via 172.28.5.3 on eth0
172.28.1.0/24        unicast [direct1 14:49:47.193] * (240)
        dev eth1
172.28.2.0/24        unicast [bgp1 14:49:51.290] * (100) [AS65002i]
        via 172.28.5.3 on eth0
ines@ines-VirtualBox:~/Bureau/rvn$ sudo docker compose -f compose.yml exec right-bird birdc show route
BIRD 3.1.4 ready.
Table master4:
172.28.5.0/24        unicast [direct1 14:49:47.261] * (240)
        dev eth0
                     unicast [bgp1 14:49:51.290] (100) [AS65001i]
        via 172.28.5.2 on eth0
172.28.2.0/24        unicast [direct1 14:49:47.261] * (240)
        dev eth1
172.28.1.0/24        unicast [bgp1 14:49:51.290] * (100) [AS65001i]
        via 172.28.5.2 on eth0
```
Les pings à travers le réseau commun de peering marche encore :
```
ines@ines-VirtualBox:~/Bureau/rvn$ sudo docker compose -f compose.yml exec left-bird  sh -lc "ping -c 3 172.28.5.3"
PING 172.28.5.3 (172.28.5.3): 56 data bytes
64 bytes from 172.28.5.3: seq=0 ttl=64 time=0.099 ms
64 bytes from 172.28.5.3: seq=1 ttl=64 time=0.193 ms
^C
--- 172.28.5.3 ping statistics ---
2 packets transmitted, 2 packets received, 0% packet loss
round-trip min/avg/max = 0.099/0.146/0.193 ms
ines@ines-VirtualBox:~/Bureau/rvn$ sudo docker compose -f compose.yml exec right-bird sh -lc "ping -c 3 172.28.5.2"
PING 172.28.5.2 (172.28.5.2): 56 data bytes
64 bytes from 172.28.5.2: seq=0 ttl=64 time=0.137 ms
64 bytes from 172.28.5.2: seq=1 ttl=64 time=0.134 ms
^C64 bytes from 172.28.5.2: seq=2 ttl=64 time=0.127 ms

--- 172.28.5.2 ping statistics ---
3 packets transmitted, 3 packets received, 0% packet loss
round-trip min/avg/max = 0.127/0.132/0.137 ms
```
Test du right_bird vers l'interface privé du left_bird:
right:172.28.1.2 vers left:172.28.2.3 marche grace au BGP +forwarding 
```
ines@ines-VirtualBox:~/Bureau/rvn$ sudo docker compose -f compose.yml exec right-bird sh -lc "ping -c 3 172.28.1.2"
PING 172.28.1.2 (172.28.1.2): 56 data bytes
64 bytes from 172.28.1.2: seq=0 ttl=64 time=0.099 ms
64 bytes from 172.28.1.2: seq=1 ttl=64 time=0.096 ms
^C
--- 172.28.1.2 ping statistics ---
2 packets transmitted, 2 packets received, 0% packet loss
round-trip min/avg/max = 0.096/0.097/0.099 ms
```
Test ping du left_bird vers l'addresse privé du right_bird 172.28.2.3 marche aussi :
```
ines@ines-VirtualBox:~/Bureau/rvn$ sudo docker compose -f compose.yml exec left-bird  sh -lc "ping -c 3 172.28.2.3"
PING 172.28.2.3 (172.28.2.3): 56 data bytes
64 bytes from 172.28.2.3: seq=0 ttl=64 time=0.178 ms
64 bytes from 172.28.2.3: seq=1 ttl=64 time=0.103 ms
^C
--- 172.28.2.3 ping statistics ---
2 packets transmitted, 2 packets received, 0% packet loss
round-trip min/avg/max = 0.103/0.140/0.178 ms
```
cela montre que le routage inter-Lan passe bien via le peering et les routes sont aapprises par BGP 

Comment BGP marche : Chaque routeur connait ses réseaux directs (son LAN + le peering) via protocol direct.
BGP s’établit sur le lien de peering (TCP/179 entre 172.28.5.2 et 172.28.5.3).
puisque chaque réseau bird a con propre AS 65001 /65002 dans c'est le cas de EBGP ou les voisins dans des AS différent donc chaque routeur annonce à l’autre ses réseau directs (ici 172.28.1.0/24 pour left_bird ou 172.28.2.0/24 pour right_bird).
puis les routeur importe les routes BGP apprises et les installe dans la table du noyau via protocol kernel.Avec ip_forward=1, le noyau transfère les paquets entre ses interfaces :Pour joindre 172.28.2.3, left route via 172.28.5.3 (right) sur le peering.
Pour joindre 172.28.1.2, right route via 172.28.5.2 (left).
Résultat : les deux LAN isolés deviennent joignables l’un depuis l’autre sans de configuration des routes statiques grâce aux annonces BGP sa permet à échanger dynamiquement les routes des LAN et protocol kernel les inséres dans la table système pour que le forwarding Linux permet de les routers.