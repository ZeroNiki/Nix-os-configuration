---
name: vagrant-lab
description: Use when asked to create or change a Vagrantfile or a test/lab environment (Kubernetes cluster, kubeadm, CKA practice, multi-VM stands) on this NixOS machine. Covers the libvirt provider, networking and provisioning conventions.
---

# Тестовый стенд на Vagrant

## Окружение

- Провайдер по умолчанию: **libvirt** (`VAGRANT_DEFAULT_PROVIDER=libvirt`, плагин `vagrant-libvirt` идёт с vagrant из nixpkgs). VirtualBox на этой машине нет.
- Значит box должен иметь вариант для libvirt. Проверенные: `generic/ubuntu2204`, `generic/debian12`, `bento/ubuntu-24.04` (проверь на app.vagrantup.com, что есть provider `libvirt`).
- Ресурсы ноутбука: оставляй хосту минимум 4 GB RAM. Типичный стенд CKA: 1 control plane (2 CPU, 2–4 GB) + 2 worker (2 CPU, 2 GB).

## Как писать Vagrantfile

1. Список машин задавай массивом/хэшем вверху файла, чтобы число нод менялось в одном месте.
2. Сеть: `config.vm.network "private_network", ip: "192.168.56.x"`, статические IP. Для libvirt укажи `libvirt__network_name` при нескольких стендах, чтобы сети не пересекались.
3. Provisioning: shell-скрипты в соседней папке `scripts/` (`common.sh`, `control-plane.sh`, `worker.sh`), а не огромный inline в Vagrantfile.
4. Скрипты идемпотентные (`set -euo pipefail`, проверка «уже сделано?»), чтобы `vagrant provision` можно было повторить.
5. Для kubeadm: отключить swap, модули `overlay` и `br_netfilter`, sysctl для bridge, containerd с `SystemdCgroup = true`, версии kubeadm/kubelet/kubectl зафиксированы одной переменной.
6. Join-команду передавай через общую папку (`/vagrant`) или `kubeadm token create --print-join-command`, а не руками.

## Если это учебная задача (CKA)

- Стенд поднимает ИИ, а задачу внутри стенда решаю я. Не настраивай то, что является предметом упражнения (например NetworkPolicy, upgrade, etcd backup), если я об этом не просил.
- В конце дай короткую шпаргалку: `vagrant up`, `vagrant ssh <нода>`, `vagrant halt`, `vagrant destroy -f` и как проверить, что стенд готов.

## Не делай без запроса

- `vagrant up` / `vagrant destroy` не запускай сам, только предложи команду.
