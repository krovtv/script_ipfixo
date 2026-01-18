# Infra Linux Setup

Script de automação para configuração inicial de servidores Linux.

## O que o script faz
- Configura IP fixo
- Remove DHCP
- Ajusta gateway
- Persiste configuração de rede
- Desativa IPv6

## Requisitos
- Debian/Ubuntu
- Execução como root

## Uso
```bash
chmod +x setup.sh
./setup.sh
