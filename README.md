# Formation kubernetes

Bienvenue sur le repo du lab de la formation.

Pour commencer veuillez cloner ce repo, puis installer qemu à l'aide du script d'installation setup_qemu.

```sh
./setup_qemu.sh 3
```

Une fois le script initié vous pourrez récupérer les addresses IPs associés aux VMs avec get_ips.sh.

```sh
./get_ips.sh 3
```

Nous allons ensuite configurer les machines du cluster, commençons par les masters :

Sur le premier :
```sh
sudo apt update && sudo apt install keepalived -y

sudo tee /etc/keepalived/keepalived.conf <<EOF
vrrp_instance VI_1 {
    state MASTER
    interface enp1s0
    virtual_router_id 51
    priority 101
    advert_int 1
    authentication {
        auth_type PASS
        auth_pass 42pass
    }
    virtual_ipaddress {
        192.168.122.250/24
    }
}
EOF

NODE_IP=
curl -sfL https://get.k3s.io | sh -s - server --cluster-init --write-kubeconfig-mode 644 --tls-san $NODE_VIP --node-ip $NODE_IP --advertise-address $NODE_IP --bind-address $NODE_IP
sudo cat /var/lib/rancher/k3s/server/node-token
```
Nous allons récupérer notre token puis configurer la deuxième machine.


Sur le deuxième : 
```sh
sudo apt update && sudo apt install keepalived -y

sudo tee /etc/keepalived/keepalived.conf <<EOF
vrrp_instance VI_1 {
    state BACKUP
    interface enp1s0
    virtual_router_id 51
    priority 100
    advert_int 1
    authentication {
        auth_type PASS
        auth_pass 42pass
    }
    virtual_ipaddress {
        192.168.122.250/24
    }
}
EOF

MASTER_IP=
NODE_IP=
TOKEN=
curl -sfL https://get.k3s.io | sh -s - server --server https://$MASTER_IP:6443 --token $TOKEN --node-ip $NODE_IP --advertise-address $NODE_IP --bind-address $NODE_IP
```

Ensuite nous allons installer un agent sur la dernière machine : 

```sh
MASTER_VIP=
TOKEN=
curl -sfL https://get.k3s.io | K3S_URL="https://$MASTER_VIP:6443" K3S_TOKEN="$TOKEN" sh -
```

en cas de problème il est possible de désinstaller de manière propre : 
```sh
sudo /usr/local/bin/k3s-uninstall.sh 2>/dev/null
sudo /usr/local/bin/k3s-agent-uninstall.sh 2>/dev/null
sudo rm -rf /etc/rancher /var/lib/rancher /etc/systemd/system/k3s*
sudo systemctl daemon-reload
```


Une fois tout installé il est possible de récupérer la configuration kubectl :
```sh
mkdir -p ~/.kube
scp ubuntu@NODE_IP:/etc/rancher/k3s/k3s.yaml ~/.kube/config
```
