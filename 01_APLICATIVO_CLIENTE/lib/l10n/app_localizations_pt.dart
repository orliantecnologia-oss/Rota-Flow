// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'RotaFlow';

  @override
  String get brandTagline => 'Sua próxima viagem começa aqui.';

  @override
  String get loadingAppSemantics => 'Carregando aplicativo RotaFlow';

  @override
  String get skipButton => 'Pular';

  @override
  String get continueButton => 'Continuar';

  @override
  String get startNowButton => 'Começar agora';

  @override
  String get onboardingTitle1Start => 'Sua viagem começa com ';

  @override
  String get onboardingTitle1Highlight => 'um toque.';

  @override
  String get onboardingDesc1 =>
      'Encontre destinos, consulte horários e garanta sua passagem sem sair de casa.';

  @override
  String get onboardingTitle2Start => 'Você escolhe ';

  @override
  String get onboardingTitle2Highlight => 'onde viajar.';

  @override
  String get onboardingDesc2 =>
      'Selecione sua poltrona no mapa interativo e viaje com muito mais tranquilidade.';

  @override
  String get onboardingTitle3Start => 'Sua passagem sempre ';

  @override
  String get onboardingTitle3Highlight => 'com você.';

  @override
  String get onboardingDesc3 =>
      'Pague com Pix e tenha seu bilhete digital pronto para embarcar em segundos.';

  @override
  String get navHome => 'Início';

  @override
  String get navTrips => 'Viagens';

  @override
  String get navHelp => 'Ajuda';

  @override
  String get navAccount => 'Conta';

  @override
  String get drawerTitle => 'Menu principal';

  @override
  String get drawerOpenMenuLabel => 'Abrir menu lateral';

  @override
  String get drawerCloseMenuLabel => 'Fechar menu lateral';

  @override
  String get drawerSearchTickets => 'Buscar passagens';

  @override
  String get drawerMyTrips => 'Minhas viagens';

  @override
  String get drawerHelpCenter => 'Central de ajuda';

  @override
  String get drawerMyAccount => 'Minha conta';

  @override
  String get drawerWhatsappSupport => 'Atendimento WhatsApp';

  @override
  String get drawerSignOut => 'Sair da conta';

  @override
  String get drawerSignInOrCreate => 'Entrar ou criar conta';

  @override
  String get drawerFooterLabel => 'RotaFlow • Mobilidade Rodoviária';

  @override
  String get visitorName => 'Visitante';

  @override
  String get visitorSubtitle => 'Entre para gerenciar suas viagens';

  @override
  String get notificationsTitle => 'Notificações';

  @override
  String get notificationsEmpty => 'Nenhum aviso pendente no momento.';

  @override
  String get notificationsButtonLabel => 'Notificações de viagem';

  @override
  String get accountButtonLabel => 'Acessar conta';

  @override
  String greetingHello(String name) {
    return 'Olá, $name!';
  }

  @override
  String get homeHeroTitleStart => 'Vamos ';

  @override
  String get homeHeroTitleHighlight => 'viajar?';

  @override
  String get homeHeroSubtitle =>
      'O próximo destino está mais perto do que você imagina.';

  @override
  String get homeSearchHeader => 'Para onde vamos hoje?';

  @override
  String get originLabel => 'De onde você sai?';

  @override
  String get destinationLabel => 'Para onde você vai?';

  @override
  String get swapCitiesLabel => 'Inverter origem e destino';

  @override
  String get sameOriginDestError => 'Origem e destino não podem ser iguais.';

  @override
  String get todayChip => 'Hoje';

  @override
  String get tomorrowChip => 'Amanhã';

  @override
  String get travelDateLabel => 'Data da viagem';

  @override
  String get passengersLabel => 'Passageiros';

  @override
  String get passengerSingular => '1 passageiro';

  @override
  String passengerPlural(int count) {
    return '$count passageiros';
  }

  @override
  String get searchTripsCta => 'Buscar viagens';

  @override
  String get popularDestinationsTitle => 'Destinos populares';

  @override
  String get nextTripTitle => 'Sua próxima viagem';

  @override
  String get seeAllLabel => 'Ver todas';

  @override
  String get seeTicketButton => 'Ver passagem';

  @override
  String get noScheduledTripTitle => 'Nenhuma viagem agendada';

  @override
  String get noScheduledTripSubtitle =>
      'Use a busca acima para encontrar sua próxima rota em segundos.';

  @override
  String seatLabelShort(String seat) {
    return 'Poltrona $seat';
  }

  @override
  String get statusConfirmed => 'Confirmada';

  @override
  String get statusCancelled => 'Cancelada';

  @override
  String get statusUsed => 'Concluída';

  @override
  String get loginWelcomeLine1 => 'Bem-vindo';

  @override
  String get loginWelcomeLine2 => 'de volta!';

  @override
  String get loginSubtitle => 'Acesse sua conta e continue sua viagem.';

  @override
  String get emailOrPhoneLabel => 'E-mail ou telefone';

  @override
  String get passwordLabel => 'Senha';

  @override
  String get forgotPasswordLabel => 'Esqueci minha senha';

  @override
  String get forgotPasswordSent =>
      'Link de recuperação enviado para o seu e-mail cadastrado.';

  @override
  String get signInButton => 'Entrar';

  @override
  String get orContinueWith => 'ou continue com';

  @override
  String get signInWithCodeButton => 'Acessar com código de verificação';

  @override
  String verificationCodeSent(String identifier) {
    return 'Código de verificação validado para $identifier.';
  }

  @override
  String get noAccountPrompt => 'Ainda não tem uma conta?';

  @override
  String get createAccountLink => 'Criar conta';

  @override
  String get registerTitle => 'Crie sua conta.';

  @override
  String get registerSubtitle =>
      'Cadastre-se para reservar suas próximas viagens.';

  @override
  String get fullNameHint => 'Nome completo';

  @override
  String get cpfHint => 'CPF';

  @override
  String get emailHint => 'E-mail';

  @override
  String get phoneHint => 'Telefone com DDD';

  @override
  String get confirmPasswordHint => 'Confirmar senha';

  @override
  String get termsAcceptancePrefix => 'Li e aceito os ';

  @override
  String get termsOfUseLabel => 'Termos de Uso';

  @override
  String get termsAcceptanceMiddle => ' e a ';

  @override
  String get privacyPolicyLabel => 'Política de Privacidade';

  @override
  String get createMyAccountButton => 'Criar minha conta';

  @override
  String get alreadyHaveAccountPrompt => 'Já possui cadastro?';

  @override
  String get goToLoginLink => 'Fazer login';

  @override
  String get resultsTitle => 'Viagens disponíveis';

  @override
  String get resultsFoundSubtitle => 'Encontramos opções para sua viagem.';

  @override
  String get resultsEmptySubtitle =>
      'Nenhuma viagem encontrada para os filtros selecionados.';

  @override
  String get sortEarliest => 'Mais cedo';

  @override
  String get sortLowestPrice => 'Menor preço';

  @override
  String get sortFastest => 'Mais rápido';

  @override
  String get filterAllVehicles => 'Todos veículos';

  @override
  String get filterVan => 'Van';

  @override
  String get filterBus => 'Ônibus';

  @override
  String get filterMicro => 'Micro';

  @override
  String get bestOptionBadge => 'Melhor opção';

  @override
  String get perPassengerLabel => 'por passageiro';

  @override
  String availableSeatsCount(int count) {
    return '$count assentos livres';
  }

  @override
  String get selectButton => 'Selecionar';

  @override
  String get editSearchButton => 'Editar';

  @override
  String get trustBarTitle => 'Compra 100% segura';

  @override
  String get trustBarSubtitle =>
      'Seus dados e pagamento protegidos com confirmação instantânea via Pix.';

  @override
  String get noTripsTitle => 'Nenhuma viagem disponível';

  @override
  String get noTripsSubtitle =>
      'Tente alterar a data ou limpar o filtro de veículo.';

  @override
  String get showAllVehiclesButton => 'Mostrar todos os veículos';

  @override
  String get errorLoadingTrips => 'Não foi possível carregar as viagens.';

  @override
  String get tryAgainButton => 'Tentar novamente';

  @override
  String get tripDetailsTitle => 'Detalhes da viagem';

  @override
  String get tripDetailsSubtitle =>
      'Confira todas as informações antes de reservar.';

  @override
  String get shareTripLabel => 'Compartilhar viagem';

  @override
  String get departureLabel => 'Saída';

  @override
  String get estimatedArrivalLabel => 'Chegada estimada';

  @override
  String get tripDurationLabel => 'Duração da viagem';

  @override
  String get importantInfoTitle => 'Informações importantes';

  @override
  String get cancellationInfoTitle => 'Cancelamento';

  @override
  String get baggageInfoTitle => 'Bagagem';

  @override
  String get boardingInfoTitle => 'Embarque';

  @override
  String get startingFromLabel => 'A partir de';

  @override
  String get chooseSeatsButton => 'Escolher poltronas';

  @override
  String get tripNotFound => 'Viagem não encontrada.';

  @override
  String get backToHomeButton => 'Voltar ao início';

  @override
  String get seatMapTitle => 'Escolha sua poltrona';

  @override
  String get seatMapSubtitle => 'Selecione onde deseja viajar';

  @override
  String get seatAvailable => 'Disponível';

  @override
  String get seatSelected => 'Selecionada';

  @override
  String get seatTaken => 'Ocupada';

  @override
  String get seatBlocked => 'Bloqueada';

  @override
  String get seatAccessible => 'Acessível';

  @override
  String get driverCabinLabel => 'MOTORISTA';

  @override
  String get frontLabel => 'Frente';

  @override
  String get seatHoldNotice =>
      'As poltronas selecionadas ficam reservadas por 10 minutos durante a compra.';

  @override
  String get seatSingular => '1 poltrona';

  @override
  String seatPlural(int count) {
    return '$count poltronas';
  }

  @override
  String get stepperSeats => 'Poltronas';

  @override
  String get stepperPassengers => 'Passageiros';

  @override
  String get stepperSummary => 'Resumo';

  @override
  String get stepperPayment => 'Pix';

  @override
  String get passengersTitle => 'Quem vai viajar?';

  @override
  String get passengersSubtitle => 'Preencha os dados de cada passageiro';

  @override
  String get sameAsBuyerLabel =>
      'Os dados do comprador são os mesmos do 1º passageiro.';

  @override
  String passengerCardTitle(int index) {
    return 'Passageiro $index';
  }

  @override
  String get passengerNamePlaceholder => 'Nome igual ao documento com foto';

  @override
  String get cpfPlaceholder => '000.000.000-00';

  @override
  String get subtotalLabel => 'Subtotal';

  @override
  String get holdGuaranteedPrefix => 'Reserva garantida por';

  @override
  String get holdExpiredLabel => 'Tempo de reserva expirado';

  @override
  String get summaryTitle => 'Revise sua viagem';

  @override
  String get couponQuestion => 'Tem um cupom de desconto? (Ex.: ROTA10)';

  @override
  String get couponInputHint => 'Digite seu cupom';

  @override
  String get applyButton => 'Aplicar';

  @override
  String get quickCouponLabel => 'Cupons disponíveis:';

  @override
  String get financialSummaryTitle => 'Resumo financeiro';

  @override
  String ticketsLineLabel(int count, String unitPrice) {
    return 'Passagem (${count}x $unitPrice)';
  }

  @override
  String get convenienceFeeLabel => 'Taxa de conveniência';

  @override
  String discountLineLabel(String code) {
    return 'Desconto ($code)';
  }

  @override
  String get totalLabel => 'Total';

  @override
  String get totalToPayLabel => 'Total a pagar';

  @override
  String get acceptRulesLabel =>
      'Li e concordo com a política de cancelamento e regras de embarque da transportadora.';

  @override
  String get acceptRulesError =>
      'Confirme que leu as condições da viagem antes de continuar.';

  @override
  String get goToPaymentButton => 'Ir para pagamento';

  @override
  String get pixPaymentTitle => 'Pagamento via Pix';

  @override
  String get reservationNumberPrefix => 'Reserva #';

  @override
  String get scanQrHeadline => 'Pague escaneando o QR Code';

  @override
  String get scanQrBody =>
      'Abra o aplicativo do seu banco e escaneie o código ou copie a chave abaixo para concluir o pagamento.';

  @override
  String get copyPixCodeButton => 'Copiar código Pix';

  @override
  String get pixCodeCopiedButton => 'Código Pix copiado!';

  @override
  String get pixExpiredAlert => 'O tempo deste Pix expirou.';

  @override
  String get searchNewTripButton => 'Buscar nova viagem';

  @override
  String get awaitingPaymentStatus => 'Aguardando confirmação do pagamento';

  @override
  String get confirmPixInstantButton => 'Já realizei o pagamento (Confirmar)';

  @override
  String get pixSecurityFooter =>
      'Seu pagamento é processado em ambiente seguro.';

  @override
  String get confirmationHeadline => 'Passagem confirmada!';

  @override
  String get confirmationSubtitle =>
      'Está tudo certo! Sua viagem já está garantida.';

  @override
  String get routeLabel => 'Trecho';

  @override
  String get dateTimeLabel => 'Data e horário';

  @override
  String get passengerLabel => 'Passageiro';

  @override
  String get seatLabel => 'Poltrona';

  @override
  String get viewMyTicketButton => 'Ver minha passagem';

  @override
  String get myTripsTitle => 'Minhas viagens';

  @override
  String get myTripsSubtitle => 'Acompanhe suas reservas em um só lugar.';

  @override
  String get tabUpcoming => 'Próximas';

  @override
  String get tabCompleted => 'Concluídas';

  @override
  String get tabCancelled => 'Canceladas';

  @override
  String get noTripsInTabTitle => 'Nenhuma viagem nesta aba';

  @override
  String get noTripsInTabSubtitle =>
      'Quando você reservar uma passagem, ela aparecerá aqui com seu QR Code.';

  @override
  String get ticketTitle => 'Minha passagem';

  @override
  String get ticketNotFound => 'Passagem não encontrada.';

  @override
  String get viewMyTripsButton => 'Ver minhas viagens';

  @override
  String get highBrightnessTooltip =>
      'Aumentar brilho e contraste para leitura no embarque';

  @override
  String get ticketNumberLabel => 'Bilhete Nº';

  @override
  String get dateLabel => 'Data';

  @override
  String get boardingTimeLabel => 'Embarque';

  @override
  String get vehicleAndStopLabel => 'Veículo e Local';

  @override
  String get ticketCancelledTitle => 'Bilhete cancelado';

  @override
  String get ticketCancelledDesc =>
      'Este bilhete foi cancelado e não é válido para embarque.';

  @override
  String get presentQrInstruction =>
      'Apresente este código no momento do embarque.';

  @override
  String get saveTicketButton => 'Salvar bilhete';

  @override
  String get shareButton => 'Compartilhar';

  @override
  String get requestCancellationButton => 'Solicitar cancelamento';

  @override
  String get cancelTripTitle => 'Cancelar viagem';

  @override
  String get cancellationConditionsTitle => 'Condições de cancelamento';

  @override
  String get originalAmountLabel => 'Valor original da passagem';

  @override
  String get retentionFeeLabel => 'Taxa ou retenção aplicável';

  @override
  String get estimatedRefundLabel => 'Valor estimado do reembolso';

  @override
  String get refundEtaNote =>
      'Prazo estimado de processamento via Pix: até 1 dia útil após a confirmação.';

  @override
  String get cancellationReviewHint =>
      'Confira as condições antes de confirmar o cancelamento. O bilhete será invalidado imediatamente.';

  @override
  String get keepMyTripButton => 'Manter minha viagem';

  @override
  String get confirmCancellationButton => 'Confirmar cancelamento';

  @override
  String get profileTitle => 'Minha conta';

  @override
  String get signInTitle => 'Acesse sua conta';

  @override
  String get signInSubtitle =>
      'Entre para gerenciar seus dados pessoais, documentos e histórico de viagens.';

  @override
  String get quickAccessProfileButton => 'Entrar com perfil de passageiro';

  @override
  String get changePhotoTitle => 'Foto de perfil';

  @override
  String get takePhotoCamera => 'Tirar foto agora (Câmera)';

  @override
  String get chooseFromGallery => 'Escolher da Galeria';

  @override
  String get removePhoto => 'Remover foto atual';

  @override
  String get personalDataMenu => 'Dados pessoais';

  @override
  String get securityPasswordMenu => 'Segurança e privacidade';

  @override
  String get appearanceMenu => 'Aparência do aplicativo';

  @override
  String get themeSystem => 'Seguir sistema';

  @override
  String get themeLight => 'Tema claro';

  @override
  String get themeDark => 'Tema escuro';

  @override
  String get termsMenu => 'Termos de uso e privacidade';

  @override
  String get whatsappContactMenu => 'Fale conosco (WhatsApp)';

  @override
  String get deleteAccountLgpd => 'Solicitar exclusão de conta (LGPD)';

  @override
  String appVersionLabel(String version, String build) {
    return 'Versão $version ($build)';
  }

  @override
  String get helpTitle => 'Como podemos ajudar?';

  @override
  String get helpSubtitle => 'Estamos aqui para facilitar sua viagem.';

  @override
  String get helpSearchPlaceholder => 'Pesquise uma dúvida...';

  @override
  String get faqSectionTitle => 'Perguntas frequentes';

  @override
  String get needSupportTitle => 'Precisa de atendimento?';

  @override
  String get needSupportDesc =>
      'Nossa equipe de suporte atende todos os dias para tirar dúvidas sobre sua viagem.';

  @override
  String get talkWhatsappButton => 'Falar pelo WhatsApp';

  @override
  String get genericErrorWidgetTitle => 'Não foi possível exibir esta seção.';

  @override
  String get genericErrorWidgetAction => 'Tente atualizar a tela.';
}
