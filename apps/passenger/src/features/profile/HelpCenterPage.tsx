import React, { useState } from 'react';
import { Search, ChevronDown, MessageCircle, Ticket, CreditCard, Briefcase, ShieldCheck } from 'lucide-react';
import { MobileShell } from '../../components/ui/MobileShell';
import { Button } from '../../components/ui/Button';
import { useTenantTheme } from '../../theme/ThemeProvider';

const FAQS = [
  {
    q: 'Como comprar uma passagem?',
    a: 'Na tela inicial, escolha origem, destino, data e quantidade de passageiros. Selecione a viagem desejada, escolha sua poltrona no mapa interativo e conclua o pagamento via Pix.',
  },
  {
    q: 'Como pagar com Pix?',
    a: 'No checkout, geramos um QR Code e o código Pix Copia e Cola com validade de 10 minutos. Assim que você pagar no app do seu banco, sua passagem é emitida automaticamente.',
  },
  {
    q: 'Onde encontro minha passagem?',
    a: 'Todas as suas passagens confirmadas ficam disponíveis na aba "Minhas viagens" no menu inferior, prontas para apresentar o QR Code no embarque.',
  },
  {
    q: 'Como cancelar minha viagem?',
    a: 'Acesse "Minhas viagens", abra a passagem desejada e toque em "Solicitar cancelamento". Você verá o valor exato do reembolso de acordo com a política da transportadora antes de confirmar.',
  },
  {
    q: 'O que preciso apresentar no embarque?',
    a: 'Apresente o QR Code da sua passagem digital junto com um documento oficial com foto (RG ou CNH).',
  },
] as const;

export function HelpCenterPage() {
  const [query, setQuery] = useState('');
  const [openIndex, setOpenIndex] = useState<number | null>(0);
  const { settings } = useTenantTheme();

  const filteredFaqs = FAQS.filter(
    (item) =>
      item.q.toLowerCase().includes(query.toLowerCase()) ||
      item.a.toLowerCase().includes(query.toLowerCase()),
  );

  return (
    <MobileShell showBottomNav className="bg-surface-bg">
      <header className="bg-white px-5 pt-5 pb-4 border-b border-slate-100">
        <h1 className="text-xl font-extrabold text-navy-900">Como podemos ajudar?</h1>
        <p className="text-xs text-ink-secondary mt-0.5">
          Estamos aqui para facilitar sua viagem.
        </p>

        <div className="relative mt-4">
          <Search className="w-4 h-4 text-ink-secondary absolute left-3.5 top-1/2 -translate-y-1/2" />
          <input
            type="search"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="Pesquise uma dúvida..."
            className="w-full min-h-[44px] pl-10 pr-4 rounded-xl bg-surface-bg border border-slate-200 text-sm focus:outline-none focus:ring-2 focus:ring-orange-500"
          />
        </div>
      </header>

      <div className="px-4 pt-4 pb-8 space-y-5">
        {/* Categories */}
        <div className="grid grid-cols-2 gap-2.5">
          {[
            { icon: Ticket, label: 'Comprar passagens' },
            { icon: CreditCard, label: 'Pagamentos Pix' },
            { icon: Briefcase, label: 'Minhas viagens' },
            { icon: ShieldCheck, label: 'Embarque e bagagem' },
          ].map(({ icon: Icon, label }) => (
            <div
              key={label}
              className="bg-white rounded-2xl p-3.5 shadow-soft border border-slate-100 flex items-center gap-2.5"
            >
              <div className="w-9 h-9 rounded-xl bg-orange-500/10 text-orange-500 flex items-center justify-center shrink-0">
                <Icon className="w-4 h-4" />
              </div>
              <span className="text-xs font-bold text-navy-900 leading-tight">{label}</span>
            </div>
          ))}
        </div>

        {/* FAQ Accordion */}
        <section className="space-y-2">
          <h2 className="text-sm font-bold text-navy-900">Perguntas frequentes</h2>
          <div className="bg-white rounded-2xl shadow-soft border border-slate-100 divide-y divide-slate-100">
            {filteredFaqs.map((item, idx) => {
              const isOpen = openIndex === idx;
              return (
                <div key={item.q}>
                  <button
                    type="button"
                    aria-expanded={isOpen}
                    onClick={() => setOpenIndex(isOpen ? null : idx)}
                    className="w-full px-4 py-3.5 flex items-center justify-between gap-2 text-left text-xs font-bold text-navy-900"
                  >
                    <span>{item.q}</span>
                    <ChevronDown
                      className={`w-4 h-4 text-ink-secondary shrink-0 transition-transform ${
                        isOpen ? 'rotate-180' : ''
                      }`}
                    />
                  </button>
                  {isOpen && (
                    <p className="px-4 pb-3.5 text-xs text-ink-secondary leading-relaxed">{item.a}</p>
                  )}
                </div>
              );
            })}
          </div>
        </section>

        {/* WhatsApp CTA */}
        <div className="bg-navy-900 text-white rounded-2xl p-4 space-y-2.5">
          <h2 className="text-sm font-bold">Precisa de atendimento?</h2>
          <p className="text-xs text-slate-300">
            Nossa equipe de suporte atende todos os dias para tirar dúvidas sobre sua viagem.
          </p>
          <a
            href={`https://wa.me/${settings.supportWhatsapp}`}
            target="_blank"
            rel="noreferrer"
            className="block"
          >
            <Button fullWidth>
              <MessageCircle className="w-4 h-4" />
              <span>Falar pelo WhatsApp</span>
            </Button>
          </a>
        </div>
      </div>
    </MobileShell>
  );
}
