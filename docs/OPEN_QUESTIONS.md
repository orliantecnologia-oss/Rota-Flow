# Perguntas em Aberto — RotaFlow

Conforme a Seção 2.4 e Seção 17 de `docs/SPEC.md`, os itens abaixo dependem de definição de negócio/regulatória antes da operação comercial real:

1. **Enquadramento Regulatório (Bloqueante para venda real):** A transportadora-piloto opera linha regular (ANTT / DETRO-RJ / DER) ou fretamento? Quais autorizações e documentos fiscais (BP-e / NF-e) se aplicam?
2. **Fluxo Financeiro / Split:** Quem recebe o pagamento diretamente — a transportadora (split no gateway) ou a plataforma com repasse posterior?
3. **Gateway de Pagamento:** Qual provedor Pix será contratado em produção e quais as taxas de emissão e estorno?
4. **Política de Cancelamento e Reembolso:** Quais prazos (ex.: até 2h ou 3h antes do embarque) e percentuais de retenção/multa serão adotados pela transportadora-piloto?
5. **Prazo de Bloqueio de Poltrona (`seat_hold_minutes`):** Sugestão inicial de 10 a 15 minutos — validar com a operação.
6. **Taxa de Conveniência:** Haverá taxa de conveniência ao passageiro? Como será apresentada no resumo financeiro?
7. **Dados Obrigatórios por Passageiro:** Além de nome completo e CPF, quando será obrigatória a data de nascimento (ex.: gratuidades ou menores)?
8. **Documentação Legal:** Termos de Uso e Política de Privacidade (LGPD) revisados por profissional jurídico antes do lançamento.
