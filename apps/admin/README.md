# RotaFlow Admin (Reservado)

Este diretório está reservado para o **Painel Administrativo Web** do ecossistema RotaFlow, conforme a Seção 5 e Seção 16 de `docs/SPEC.md`.

## Escopo Atual
- **Status:** Não implementado nesta fase (foco exclusivo no protótipo do App do Passageiro em `apps/passenger`).
- **Base preparada:** O banco de dados (`supabase/migrations/`), as políticas RLS, os papéis (`owner`, `ops_manager`, `agent`, `finance`, `driver`, `boarding_inspector`, `passenger`), a função `has_permission()`, a tabela `audit_logs` e os contratos em `packages/shared` já foram estruturados para suportar o painel futuro sem refatoração.

## Roadmap do Painel Administrativo (Futuro)
1. Login administrativo com papéis e MFA para perfis privilegiados.
2. Gestão de viagens (criar, duplicar, publicar, suspender, cancelar).
3. Rotas, pontos de embarque e veículos com editor de mapas de poltronas.
4. Central de reservas e consulta de passageiros.
5. Financeiro e relatórios básicos.
6. Funcionários e permissões.
7. Venda presencial (PDV) compartilhando o mesmo controle de poltronas.
