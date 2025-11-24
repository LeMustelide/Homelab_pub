# Documentation for HomeLab

## Wireguard VPN

### Test connection
```bash
ansible all -m ping -i hosts --key-file ~/.ssh/pulsh_vps
```

### Install Wireguard
```bash
ansible-playbook wireguardvpn_main.yml -i hosts --key-file ~/.ssh/pulsh_vps
```

Ne pas oublier de modifier le fichier `hosts` pour ajouter l'adresse IP des serveurs ainsi que les vars client_configs dans les fichiers `wireguardvpn_client.yml` et `wireguardvpn_updateconfig.yml`.


## Kubernetes

### Install Kubernetes
```bash
k0sctl apply --config k0sctl.yaml
```

### Get kubeconfig
```bash
k0sctl kubeconfig > kubeconfig.yaml
```

### Reset Kubernetes
```bash
ansible-playbook ./Ansible/ResetKube.yml -i hosts --key-file ~/.ssh/pulsh_vps
```