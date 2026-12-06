import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('pt')];

  /// No description provided for @appName.
  ///
  /// In pt, this message translates to:
  /// **'RotaFlow'**
  String get appName;

  /// No description provided for @brandTagline.
  ///
  /// In pt, this message translates to:
  /// **'Sua próxima viagem começa aqui.'**
  String get brandTagline;

  /// No description provided for @loadingAppSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Carregando aplicativo RotaFlow'**
  String get loadingAppSemantics;

  /// No description provided for @skipButton.
  ///
  /// In pt, this message translates to:
  /// **'Pular'**
  String get skipButton;

  /// No description provided for @continueButton.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get continueButton;

  /// No description provided for @startNowButton.
  ///
  /// In pt, this message translates to:
  /// **'Começar agora'**
  String get startNowButton;

  /// No description provided for @onboardingTitle1Start.
  ///
  /// In pt, this message translates to:
  /// **'Sua viagem começa com '**
  String get onboardingTitle1Start;

  /// No description provided for @onboardingTitle1Highlight.
  ///
  /// In pt, this message translates to:
  /// **'um toque.'**
  String get onboardingTitle1Highlight;

  /// No description provided for @onboardingDesc1.
  ///
  /// In pt, this message translates to:
  /// **'Encontre destinos, consulte horários e garanta sua passagem sem sair de casa.'**
  String get onboardingDesc1;

  /// No description provided for @onboardingTitle2Start.
  ///
  /// In pt, this message translates to:
  /// **'Você escolhe '**
  String get onboardingTitle2Start;

  /// No description provided for @onboardingTitle2Highlight.
  ///
  /// In pt, this message translates to:
  /// **'onde viajar.'**
  String get onboardingTitle2Highlight;

  /// No description provided for @onboardingDesc2.
  ///
  /// In pt, this message translates to:
  /// **'Selecione sua poltrona no mapa interativo e viaje com muito mais tranquilidade.'**
  String get onboardingDesc2;

  /// No description provided for @onboardingTitle3Start.
  ///
  /// In pt, this message translates to:
  /// **'Sua passagem sempre '**
  String get onboardingTitle3Start;

  /// No description provided for @onboardingTitle3Highlight.
  ///
  /// In pt, this message translates to:
  /// **'com você.'**
  String get onboardingTitle3Highlight;

  /// No description provided for @onboardingDesc3.
  ///
  /// In pt, this message translates to:
  /// **'Pague com Pix e tenha seu bilhete digital pronto para embarcar em segundos.'**
  String get onboardingDesc3;

  /// No description provided for @navHome.
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get navHome;

  /// No description provided for @navTrips.
  ///
  /// In pt, this message translates to:
  /// **'Viagens'**
  String get navTrips;

  /// No description provided for @navHelp.
  ///
  /// In pt, this message translates to:
  /// **'Ajuda'**
  String get navHelp;

  /// No description provided for @navAccount.
  ///
  /// In pt, this message translates to:
  /// **'Conta'**
  String get navAccount;

  /// No description provided for @drawerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Menu principal'**
  String get drawerTitle;

  /// No description provided for @drawerOpenMenuLabel.
  ///
  /// In pt, this message translates to:
  /// **'Abrir menu lateral'**
  String get drawerOpenMenuLabel;

  /// No description provided for @drawerCloseMenuLabel.
  ///
  /// In pt, this message translates to:
  /// **'Fechar menu lateral'**
  String get drawerCloseMenuLabel;

  /// No description provided for @drawerSearchTickets.
  ///
  /// In pt, this message translates to:
  /// **'Buscar passagens'**
  String get drawerSearchTickets;

  /// No description provided for @drawerMyTrips.
  ///
  /// In pt, this message translates to:
  /// **'Minhas viagens'**
  String get drawerMyTrips;

  /// No description provided for @drawerHelpCenter.
  ///
  /// In pt, this message translates to:
  /// **'Central de ajuda'**
  String get drawerHelpCenter;

  /// No description provided for @drawerMyAccount.
  ///
  /// In pt, this message translates to:
  /// **'Minha conta'**
  String get drawerMyAccount;

  /// No description provided for @drawerWhatsappSupport.
  ///
  /// In pt, this message translates to:
  /// **'Atendimento WhatsApp'**
  String get drawerWhatsappSupport;

  /// No description provided for @drawerSignOut.
  ///
  /// In pt, this message translates to:
  /// **'Sair da conta'**
  String get drawerSignOut;

  /// No description provided for @drawerSignInOrCreate.
  ///
  /// In pt, this message translates to:
  /// **'Entrar ou criar conta'**
  String get drawerSignInOrCreate;

  /// No description provided for @drawerFooterLabel.
  ///
  /// In pt, this message translates to:
  /// **'RotaFlow • Mobilidade Rodoviária'**
  String get drawerFooterLabel;

  /// No description provided for @visitorName.
  ///
  /// In pt, this message translates to:
  /// **'Visitante'**
  String get visitorName;

  /// No description provided for @visitorSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Entre para gerenciar suas viagens'**
  String get visitorSubtitle;

  /// No description provided for @notificationsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Notificações'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum aviso pendente no momento.'**
  String get notificationsEmpty;

  /// No description provided for @notificationsButtonLabel.
  ///
  /// In pt, this message translates to:
  /// **'Notificações de viagem'**
  String get notificationsButtonLabel;

  /// No description provided for @accountButtonLabel.
  ///
  /// In pt, this message translates to:
  /// **'Acessar conta'**
  String get accountButtonLabel;

  /// No description provided for @greetingHello.
  ///
  /// In pt, this message translates to:
  /// **'Olá, {name}!'**
  String greetingHello(String name);

  /// No description provided for @homeHeroTitleStart.
  ///
  /// In pt, this message translates to:
  /// **'Vamos '**
  String get homeHeroTitleStart;

  /// No description provided for @homeHeroTitleHighlight.
  ///
  /// In pt, this message translates to:
  /// **'viajar?'**
  String get homeHeroTitleHighlight;

  /// No description provided for @homeHeroSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'O próximo destino está mais perto do que você imagina.'**
  String get homeHeroSubtitle;

  /// No description provided for @homeSearchHeader.
  ///
  /// In pt, this message translates to:
  /// **'Para onde vamos hoje?'**
  String get homeSearchHeader;

  /// No description provided for @originLabel.
  ///
  /// In pt, this message translates to:
  /// **'De onde você sai?'**
  String get originLabel;

  /// No description provided for @destinationLabel.
  ///
  /// In pt, this message translates to:
  /// **'Para onde você vai?'**
  String get destinationLabel;

  /// No description provided for @swapCitiesLabel.
  ///
  /// In pt, this message translates to:
  /// **'Inverter origem e destino'**
  String get swapCitiesLabel;

  /// No description provided for @sameOriginDestError.
  ///
  /// In pt, this message translates to:
  /// **'Origem e destino não podem ser iguais.'**
  String get sameOriginDestError;

  /// No description provided for @todayChip.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get todayChip;

  /// No description provided for @tomorrowChip.
  ///
  /// In pt, this message translates to:
  /// **'Amanhã'**
  String get tomorrowChip;

  /// No description provided for @travelDateLabel.
  ///
  /// In pt, this message translates to:
  /// **'Data da viagem'**
  String get travelDateLabel;

  /// No description provided for @passengersLabel.
  ///
  /// In pt, this message translates to:
  /// **'Passageiros'**
  String get passengersLabel;

  /// No description provided for @passengerSingular.
  ///
  /// In pt, this message translates to:
  /// **'1 passageiro'**
  String get passengerSingular;

  /// No description provided for @passengerPlural.
  ///
  /// In pt, this message translates to:
  /// **'{count} passageiros'**
  String passengerPlural(int count);

  /// No description provided for @searchTripsCta.
  ///
  /// In pt, this message translates to:
  /// **'Buscar viagens'**
  String get searchTripsCta;

  /// No description provided for @popularDestinationsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Destinos populares'**
  String get popularDestinationsTitle;

  /// No description provided for @nextTripTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua próxima viagem'**
  String get nextTripTitle;

  /// No description provided for @seeAllLabel.
  ///
  /// In pt, this message translates to:
  /// **'Ver todas'**
  String get seeAllLabel;

  /// No description provided for @seeTicketButton.
  ///
  /// In pt, this message translates to:
  /// **'Ver passagem'**
  String get seeTicketButton;

  /// No description provided for @noScheduledTripTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma viagem agendada'**
  String get noScheduledTripTitle;

  /// No description provided for @noScheduledTripSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Use a busca acima para encontrar sua próxima rota em segundos.'**
  String get noScheduledTripSubtitle;

  /// No description provided for @seatLabelShort.
  ///
  /// In pt, this message translates to:
  /// **'Poltrona {seat}'**
  String seatLabelShort(String seat);

  /// No description provided for @statusConfirmed.
  ///
  /// In pt, this message translates to:
  /// **'Confirmada'**
  String get statusConfirmed;

  /// No description provided for @statusCancelled.
  ///
  /// In pt, this message translates to:
  /// **'Cancelada'**
  String get statusCancelled;

  /// No description provided for @statusUsed.
  ///
  /// In pt, this message translates to:
  /// **'Concluída'**
  String get statusUsed;

  /// No description provided for @loginWelcomeLine1.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vindo'**
  String get loginWelcomeLine1;

  /// No description provided for @loginWelcomeLine2.
  ///
  /// In pt, this message translates to:
  /// **'de volta!'**
  String get loginWelcomeLine2;

  /// No description provided for @loginSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Acesse sua conta e continue sua viagem.'**
  String get loginSubtitle;

  /// No description provided for @emailOrPhoneLabel.
  ///
  /// In pt, this message translates to:
  /// **'E-mail ou telefone'**
  String get emailOrPhoneLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In pt, this message translates to:
  /// **'Senha'**
  String get passwordLabel;

  /// No description provided for @forgotPasswordLabel.
  ///
  /// In pt, this message translates to:
  /// **'Esqueci minha senha'**
  String get forgotPasswordLabel;

  /// No description provided for @forgotPasswordSent.
  ///
  /// In pt, this message translates to:
  /// **'Link de recuperação enviado para o seu e-mail cadastrado.'**
  String get forgotPasswordSent;

  /// No description provided for @signInButton.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get signInButton;

  /// No description provided for @orContinueWith.
  ///
  /// In pt, this message translates to:
  /// **'ou continue com'**
  String get orContinueWith;

  /// No description provided for @signInWithCodeButton.
  ///
  /// In pt, this message translates to:
  /// **'Acessar com código de verificação'**
  String get signInWithCodeButton;

  /// No description provided for @verificationCodeSent.
  ///
  /// In pt, this message translates to:
  /// **'Código de verificação validado para {identifier}.'**
  String verificationCodeSent(String identifier);

  /// No description provided for @noAccountPrompt.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não tem uma conta?'**
  String get noAccountPrompt;

  /// No description provided for @createAccountLink.
  ///
  /// In pt, this message translates to:
  /// **'Criar conta'**
  String get createAccountLink;

  /// No description provided for @registerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Crie sua conta.'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Cadastre-se para reservar suas próximas viagens.'**
  String get registerSubtitle;

  /// No description provided for @fullNameHint.
  ///
  /// In pt, this message translates to:
  /// **'Nome completo'**
  String get fullNameHint;

  /// No description provided for @cpfHint.
  ///
  /// In pt, this message translates to:
  /// **'CPF'**
  String get cpfHint;

  /// No description provided for @emailHint.
  ///
  /// In pt, this message translates to:
  /// **'E-mail'**
  String get emailHint;

  /// No description provided for @phoneHint.
  ///
  /// In pt, this message translates to:
  /// **'Telefone com DDD'**
  String get phoneHint;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar senha'**
  String get confirmPasswordHint;

  /// No description provided for @termsAcceptancePrefix.
  ///
  /// In pt, this message translates to:
  /// **'Li e aceito os '**
  String get termsAcceptancePrefix;

  /// No description provided for @termsOfUseLabel.
  ///
  /// In pt, this message translates to:
  /// **'Termos de Uso'**
  String get termsOfUseLabel;

  /// No description provided for @termsAcceptanceMiddle.
  ///
  /// In pt, this message translates to:
  /// **' e a '**
  String get termsAcceptanceMiddle;

  /// No description provided for @privacyPolicyLabel.
  ///
  /// In pt, this message translates to:
  /// **'Política de Privacidade'**
  String get privacyPolicyLabel;

  /// No description provided for @createMyAccountButton.
  ///
  /// In pt, this message translates to:
  /// **'Criar minha conta'**
  String get createMyAccountButton;

  /// No description provided for @alreadyHaveAccountPrompt.
  ///
  /// In pt, this message translates to:
  /// **'Já possui cadastro?'**
  String get alreadyHaveAccountPrompt;

  /// No description provided for @goToLoginLink.
  ///
  /// In pt, this message translates to:
  /// **'Fazer login'**
  String get goToLoginLink;

  /// No description provided for @resultsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Viagens disponíveis'**
  String get resultsTitle;

  /// No description provided for @resultsFoundSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Encontramos opções para sua viagem.'**
  String get resultsFoundSubtitle;

  /// No description provided for @resultsEmptySubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma viagem encontrada para os filtros selecionados.'**
  String get resultsEmptySubtitle;

  /// No description provided for @sortEarliest.
  ///
  /// In pt, this message translates to:
  /// **'Mais cedo'**
  String get sortEarliest;

  /// No description provided for @sortLowestPrice.
  ///
  /// In pt, this message translates to:
  /// **'Menor preço'**
  String get sortLowestPrice;

  /// No description provided for @sortFastest.
  ///
  /// In pt, this message translates to:
  /// **'Mais rápido'**
  String get sortFastest;

  /// No description provided for @filterAllVehicles.
  ///
  /// In pt, this message translates to:
  /// **'Todos veículos'**
  String get filterAllVehicles;

  /// No description provided for @filterVan.
  ///
  /// In pt, this message translates to:
  /// **'Van'**
  String get filterVan;

  /// No description provided for @filterBus.
  ///
  /// In pt, this message translates to:
  /// **'Ônibus'**
  String get filterBus;

  /// No description provided for @filterMicro.
  ///
  /// In pt, this message translates to:
  /// **'Micro'**
  String get filterMicro;

  /// No description provided for @bestOptionBadge.
  ///
  /// In pt, this message translates to:
  /// **'Melhor opção'**
  String get bestOptionBadge;

  /// No description provided for @perPassengerLabel.
  ///
  /// In pt, this message translates to:
  /// **'por passageiro'**
  String get perPassengerLabel;

  /// No description provided for @availableSeatsCount.
  ///
  /// In pt, this message translates to:
  /// **'{count} assentos livres'**
  String availableSeatsCount(int count);

  /// No description provided for @selectButton.
  ///
  /// In pt, this message translates to:
  /// **'Selecionar'**
  String get selectButton;

  /// No description provided for @editSearchButton.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get editSearchButton;

  /// No description provided for @trustBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Compra 100% segura'**
  String get trustBarTitle;

  /// No description provided for @trustBarSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Seus dados e pagamento protegidos com confirmação instantânea via Pix.'**
  String get trustBarSubtitle;

  /// No description provided for @noTripsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma viagem disponível'**
  String get noTripsTitle;

  /// No description provided for @noTripsSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Tente alterar a data ou limpar o filtro de veículo.'**
  String get noTripsSubtitle;

  /// No description provided for @showAllVehiclesButton.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar todos os veículos'**
  String get showAllVehiclesButton;

  /// No description provided for @errorLoadingTrips.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar as viagens.'**
  String get errorLoadingTrips;

  /// No description provided for @tryAgainButton.
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get tryAgainButton;

  /// No description provided for @tripDetailsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Detalhes da viagem'**
  String get tripDetailsTitle;

  /// No description provided for @tripDetailsSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Confira todas as informações antes de reservar.'**
  String get tripDetailsSubtitle;

  /// No description provided for @shareTripLabel.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar viagem'**
  String get shareTripLabel;

  /// No description provided for @departureLabel.
  ///
  /// In pt, this message translates to:
  /// **'Saída'**
  String get departureLabel;

  /// No description provided for @estimatedArrivalLabel.
  ///
  /// In pt, this message translates to:
  /// **'Chegada estimada'**
  String get estimatedArrivalLabel;

  /// No description provided for @tripDurationLabel.
  ///
  /// In pt, this message translates to:
  /// **'Duração da viagem'**
  String get tripDurationLabel;

  /// No description provided for @importantInfoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Informações importantes'**
  String get importantInfoTitle;

  /// No description provided for @cancellationInfoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cancelamento'**
  String get cancellationInfoTitle;

  /// No description provided for @baggageInfoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bagagem'**
  String get baggageInfoTitle;

  /// No description provided for @boardingInfoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Embarque'**
  String get boardingInfoTitle;

  /// No description provided for @startingFromLabel.
  ///
  /// In pt, this message translates to:
  /// **'A partir de'**
  String get startingFromLabel;

  /// No description provided for @chooseSeatsButton.
  ///
  /// In pt, this message translates to:
  /// **'Escolher poltronas'**
  String get chooseSeatsButton;

  /// No description provided for @tripNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Viagem não encontrada.'**
  String get tripNotFound;

  /// No description provided for @backToHomeButton.
  ///
  /// In pt, this message translates to:
  /// **'Voltar ao início'**
  String get backToHomeButton;

  /// No description provided for @seatMapTitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha sua poltrona'**
  String get seatMapTitle;

  /// No description provided for @seatMapSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Selecione onde deseja viajar'**
  String get seatMapSubtitle;

  /// No description provided for @seatAvailable.
  ///
  /// In pt, this message translates to:
  /// **'Disponível'**
  String get seatAvailable;

  /// No description provided for @seatSelected.
  ///
  /// In pt, this message translates to:
  /// **'Selecionada'**
  String get seatSelected;

  /// No description provided for @seatTaken.
  ///
  /// In pt, this message translates to:
  /// **'Ocupada'**
  String get seatTaken;

  /// No description provided for @seatBlocked.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueada'**
  String get seatBlocked;

  /// No description provided for @seatAccessible.
  ///
  /// In pt, this message translates to:
  /// **'Acessível'**
  String get seatAccessible;

  /// No description provided for @driverCabinLabel.
  ///
  /// In pt, this message translates to:
  /// **'MOTORISTA'**
  String get driverCabinLabel;

  /// No description provided for @frontLabel.
  ///
  /// In pt, this message translates to:
  /// **'Frente'**
  String get frontLabel;

  /// No description provided for @seatHoldNotice.
  ///
  /// In pt, this message translates to:
  /// **'As poltronas selecionadas ficam reservadas por 10 minutos durante a compra.'**
  String get seatHoldNotice;

  /// No description provided for @seatSingular.
  ///
  /// In pt, this message translates to:
  /// **'1 poltrona'**
  String get seatSingular;

  /// No description provided for @seatPlural.
  ///
  /// In pt, this message translates to:
  /// **'{count} poltronas'**
  String seatPlural(int count);

  /// No description provided for @stepperSeats.
  ///
  /// In pt, this message translates to:
  /// **'Poltronas'**
  String get stepperSeats;

  /// No description provided for @stepperPassengers.
  ///
  /// In pt, this message translates to:
  /// **'Passageiros'**
  String get stepperPassengers;

  /// No description provided for @stepperSummary.
  ///
  /// In pt, this message translates to:
  /// **'Resumo'**
  String get stepperSummary;

  /// No description provided for @stepperPayment.
  ///
  /// In pt, this message translates to:
  /// **'Pix'**
  String get stepperPayment;

  /// No description provided for @passengersTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quem vai viajar?'**
  String get passengersTitle;

  /// No description provided for @passengersSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Preencha os dados de cada passageiro'**
  String get passengersSubtitle;

  /// No description provided for @sameAsBuyerLabel.
  ///
  /// In pt, this message translates to:
  /// **'Os dados do comprador são os mesmos do 1º passageiro.'**
  String get sameAsBuyerLabel;

  /// No description provided for @passengerCardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Passageiro {index}'**
  String passengerCardTitle(int index);

  /// No description provided for @passengerNamePlaceholder.
  ///
  /// In pt, this message translates to:
  /// **'Nome igual ao documento com foto'**
  String get passengerNamePlaceholder;

  /// No description provided for @cpfPlaceholder.
  ///
  /// In pt, this message translates to:
  /// **'000.000.000-00'**
  String get cpfPlaceholder;

  /// No description provided for @subtotalLabel.
  ///
  /// In pt, this message translates to:
  /// **'Subtotal'**
  String get subtotalLabel;

  /// No description provided for @holdGuaranteedPrefix.
  ///
  /// In pt, this message translates to:
  /// **'Reserva garantida por'**
  String get holdGuaranteedPrefix;

  /// No description provided for @holdExpiredLabel.
  ///
  /// In pt, this message translates to:
  /// **'Tempo de reserva expirado'**
  String get holdExpiredLabel;

  /// No description provided for @summaryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Revise sua viagem'**
  String get summaryTitle;

  /// No description provided for @couponQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Tem um cupom de desconto? (Ex.: ROTA10)'**
  String get couponQuestion;

  /// No description provided for @couponInputHint.
  ///
  /// In pt, this message translates to:
  /// **'Digite seu cupom'**
  String get couponInputHint;

  /// No description provided for @applyButton.
  ///
  /// In pt, this message translates to:
  /// **'Aplicar'**
  String get applyButton;

  /// No description provided for @quickCouponLabel.
  ///
  /// In pt, this message translates to:
  /// **'Cupons disponíveis:'**
  String get quickCouponLabel;

  /// No description provided for @financialSummaryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Resumo financeiro'**
  String get financialSummaryTitle;

  /// No description provided for @ticketsLineLabel.
  ///
  /// In pt, this message translates to:
  /// **'Passagem ({count}x {unitPrice})'**
  String ticketsLineLabel(int count, String unitPrice);

  /// No description provided for @convenienceFeeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Taxa de conveniência'**
  String get convenienceFeeLabel;

  /// No description provided for @discountLineLabel.
  ///
  /// In pt, this message translates to:
  /// **'Desconto ({code})'**
  String discountLineLabel(String code);

  /// No description provided for @totalLabel.
  ///
  /// In pt, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @totalToPayLabel.
  ///
  /// In pt, this message translates to:
  /// **'Total a pagar'**
  String get totalToPayLabel;

  /// No description provided for @acceptRulesLabel.
  ///
  /// In pt, this message translates to:
  /// **'Li e concordo com a política de cancelamento e regras de embarque da transportadora.'**
  String get acceptRulesLabel;

  /// No description provided for @acceptRulesError.
  ///
  /// In pt, this message translates to:
  /// **'Confirme que leu as condições da viagem antes de continuar.'**
  String get acceptRulesError;

  /// No description provided for @goToPaymentButton.
  ///
  /// In pt, this message translates to:
  /// **'Ir para pagamento'**
  String get goToPaymentButton;

  /// No description provided for @pixPaymentTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pagamento via Pix'**
  String get pixPaymentTitle;

  /// No description provided for @reservationNumberPrefix.
  ///
  /// In pt, this message translates to:
  /// **'Reserva #'**
  String get reservationNumberPrefix;

  /// No description provided for @scanQrHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Pague escaneando o QR Code'**
  String get scanQrHeadline;

  /// No description provided for @scanQrBody.
  ///
  /// In pt, this message translates to:
  /// **'Abra o aplicativo do seu banco e escaneie o código ou copie a chave abaixo para concluir o pagamento.'**
  String get scanQrBody;

  /// No description provided for @copyPixCodeButton.
  ///
  /// In pt, this message translates to:
  /// **'Copiar código Pix'**
  String get copyPixCodeButton;

  /// No description provided for @pixCodeCopiedButton.
  ///
  /// In pt, this message translates to:
  /// **'Código Pix copiado!'**
  String get pixCodeCopiedButton;

  /// No description provided for @pixExpiredAlert.
  ///
  /// In pt, this message translates to:
  /// **'O tempo deste Pix expirou.'**
  String get pixExpiredAlert;

  /// No description provided for @searchNewTripButton.
  ///
  /// In pt, this message translates to:
  /// **'Buscar nova viagem'**
  String get searchNewTripButton;

  /// No description provided for @awaitingPaymentStatus.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando confirmação do pagamento'**
  String get awaitingPaymentStatus;

  /// No description provided for @confirmPixInstantButton.
  ///
  /// In pt, this message translates to:
  /// **'Já realizei o pagamento (Confirmar)'**
  String get confirmPixInstantButton;

  /// No description provided for @pixSecurityFooter.
  ///
  /// In pt, this message translates to:
  /// **'Seu pagamento é processado em ambiente seguro.'**
  String get pixSecurityFooter;

  /// No description provided for @confirmationHeadline.
  ///
  /// In pt, this message translates to:
  /// **'Passagem confirmada!'**
  String get confirmationHeadline;

  /// No description provided for @confirmationSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Está tudo certo! Sua viagem já está garantida.'**
  String get confirmationSubtitle;

  /// No description provided for @routeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Trecho'**
  String get routeLabel;

  /// No description provided for @dateTimeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Data e horário'**
  String get dateTimeLabel;

  /// No description provided for @passengerLabel.
  ///
  /// In pt, this message translates to:
  /// **'Passageiro'**
  String get passengerLabel;

  /// No description provided for @seatLabel.
  ///
  /// In pt, this message translates to:
  /// **'Poltrona'**
  String get seatLabel;

  /// No description provided for @viewMyTicketButton.
  ///
  /// In pt, this message translates to:
  /// **'Ver minha passagem'**
  String get viewMyTicketButton;

  /// No description provided for @myTripsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Minhas viagens'**
  String get myTripsTitle;

  /// No description provided for @myTripsSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Acompanhe suas reservas em um só lugar.'**
  String get myTripsSubtitle;

  /// No description provided for @tabUpcoming.
  ///
  /// In pt, this message translates to:
  /// **'Próximas'**
  String get tabUpcoming;

  /// No description provided for @tabCompleted.
  ///
  /// In pt, this message translates to:
  /// **'Concluídas'**
  String get tabCompleted;

  /// No description provided for @tabCancelled.
  ///
  /// In pt, this message translates to:
  /// **'Canceladas'**
  String get tabCancelled;

  /// No description provided for @noTripsInTabTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma viagem nesta aba'**
  String get noTripsInTabTitle;

  /// No description provided for @noTripsInTabSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Quando você reservar uma passagem, ela aparecerá aqui com seu QR Code.'**
  String get noTripsInTabSubtitle;

  /// No description provided for @ticketTitle.
  ///
  /// In pt, this message translates to:
  /// **'Minha passagem'**
  String get ticketTitle;

  /// No description provided for @ticketNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Passagem não encontrada.'**
  String get ticketNotFound;

  /// No description provided for @viewMyTripsButton.
  ///
  /// In pt, this message translates to:
  /// **'Ver minhas viagens'**
  String get viewMyTripsButton;

  /// No description provided for @highBrightnessTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Aumentar brilho e contraste para leitura no embarque'**
  String get highBrightnessTooltip;

  /// No description provided for @ticketNumberLabel.
  ///
  /// In pt, this message translates to:
  /// **'Bilhete Nº'**
  String get ticketNumberLabel;

  /// No description provided for @dateLabel.
  ///
  /// In pt, this message translates to:
  /// **'Data'**
  String get dateLabel;

  /// No description provided for @boardingTimeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Embarque'**
  String get boardingTimeLabel;

  /// No description provided for @vehicleAndStopLabel.
  ///
  /// In pt, this message translates to:
  /// **'Veículo e Local'**
  String get vehicleAndStopLabel;

  /// No description provided for @ticketCancelledTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bilhete cancelado'**
  String get ticketCancelledTitle;

  /// No description provided for @ticketCancelledDesc.
  ///
  /// In pt, this message translates to:
  /// **'Este bilhete foi cancelado e não é válido para embarque.'**
  String get ticketCancelledDesc;

  /// No description provided for @presentQrInstruction.
  ///
  /// In pt, this message translates to:
  /// **'Apresente este código no momento do embarque.'**
  String get presentQrInstruction;

  /// No description provided for @saveTicketButton.
  ///
  /// In pt, this message translates to:
  /// **'Salvar bilhete'**
  String get saveTicketButton;

  /// No description provided for @shareButton.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get shareButton;

  /// No description provided for @requestCancellationButton.
  ///
  /// In pt, this message translates to:
  /// **'Solicitar cancelamento'**
  String get requestCancellationButton;

  /// No description provided for @cancelTripTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar viagem'**
  String get cancelTripTitle;

  /// No description provided for @cancellationConditionsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Condições de cancelamento'**
  String get cancellationConditionsTitle;

  /// No description provided for @originalAmountLabel.
  ///
  /// In pt, this message translates to:
  /// **'Valor original da passagem'**
  String get originalAmountLabel;

  /// No description provided for @retentionFeeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Taxa ou retenção aplicável'**
  String get retentionFeeLabel;

  /// No description provided for @estimatedRefundLabel.
  ///
  /// In pt, this message translates to:
  /// **'Valor estimado do reembolso'**
  String get estimatedRefundLabel;

  /// No description provided for @refundEtaNote.
  ///
  /// In pt, this message translates to:
  /// **'Prazo estimado de processamento via Pix: até 1 dia útil após a confirmação.'**
  String get refundEtaNote;

  /// No description provided for @cancellationReviewHint.
  ///
  /// In pt, this message translates to:
  /// **'Confira as condições antes de confirmar o cancelamento. O bilhete será invalidado imediatamente.'**
  String get cancellationReviewHint;

  /// No description provided for @keepMyTripButton.
  ///
  /// In pt, this message translates to:
  /// **'Manter minha viagem'**
  String get keepMyTripButton;

  /// No description provided for @confirmCancellationButton.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar cancelamento'**
  String get confirmCancellationButton;

  /// No description provided for @profileTitle.
  ///
  /// In pt, this message translates to:
  /// **'Minha conta'**
  String get profileTitle;

  /// No description provided for @signInTitle.
  ///
  /// In pt, this message translates to:
  /// **'Acesse sua conta'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Entre para gerenciar seus dados pessoais, documentos e histórico de viagens.'**
  String get signInSubtitle;

  /// No description provided for @quickAccessProfileButton.
  ///
  /// In pt, this message translates to:
  /// **'Entrar com perfil de passageiro'**
  String get quickAccessProfileButton;

  /// No description provided for @changePhotoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Foto de perfil'**
  String get changePhotoTitle;

  /// No description provided for @takePhotoCamera.
  ///
  /// In pt, this message translates to:
  /// **'Tirar foto agora (Câmera)'**
  String get takePhotoCamera;

  /// No description provided for @chooseFromGallery.
  ///
  /// In pt, this message translates to:
  /// **'Escolher da Galeria'**
  String get chooseFromGallery;

  /// No description provided for @removePhoto.
  ///
  /// In pt, this message translates to:
  /// **'Remover foto atual'**
  String get removePhoto;

  /// No description provided for @personalDataMenu.
  ///
  /// In pt, this message translates to:
  /// **'Dados pessoais'**
  String get personalDataMenu;

  /// No description provided for @securityPasswordMenu.
  ///
  /// In pt, this message translates to:
  /// **'Segurança e privacidade'**
  String get securityPasswordMenu;

  /// No description provided for @appearanceMenu.
  ///
  /// In pt, this message translates to:
  /// **'Aparência do aplicativo'**
  String get appearanceMenu;

  /// No description provided for @themeSystem.
  ///
  /// In pt, this message translates to:
  /// **'Seguir sistema'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In pt, this message translates to:
  /// **'Tema claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In pt, this message translates to:
  /// **'Tema escuro'**
  String get themeDark;

  /// No description provided for @termsMenu.
  ///
  /// In pt, this message translates to:
  /// **'Termos de uso e privacidade'**
  String get termsMenu;

  /// No description provided for @whatsappContactMenu.
  ///
  /// In pt, this message translates to:
  /// **'Fale conosco (WhatsApp)'**
  String get whatsappContactMenu;

  /// No description provided for @deleteAccountLgpd.
  ///
  /// In pt, this message translates to:
  /// **'Solicitar exclusão de conta (LGPD)'**
  String get deleteAccountLgpd;

  /// No description provided for @appVersionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Versão {version} ({build})'**
  String appVersionLabel(String version, String build);

  /// No description provided for @helpTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como podemos ajudar?'**
  String get helpTitle;

  /// No description provided for @helpSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Estamos aqui para facilitar sua viagem.'**
  String get helpSubtitle;

  /// No description provided for @helpSearchPlaceholder.
  ///
  /// In pt, this message translates to:
  /// **'Pesquise uma dúvida...'**
  String get helpSearchPlaceholder;

  /// No description provided for @faqSectionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Perguntas frequentes'**
  String get faqSectionTitle;

  /// No description provided for @needSupportTitle.
  ///
  /// In pt, this message translates to:
  /// **'Precisa de atendimento?'**
  String get needSupportTitle;

  /// No description provided for @needSupportDesc.
  ///
  /// In pt, this message translates to:
  /// **'Nossa equipe de suporte atende todos os dias para tirar dúvidas sobre sua viagem.'**
  String get needSupportDesc;

  /// No description provided for @talkWhatsappButton.
  ///
  /// In pt, this message translates to:
  /// **'Falar pelo WhatsApp'**
  String get talkWhatsappButton;

  /// No description provided for @genericErrorWidgetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível exibir esta seção.'**
  String get genericErrorWidgetTitle;

  /// No description provided for @genericErrorWidgetAction.
  ///
  /// In pt, this message translates to:
  /// **'Tente atualizar a tela.'**
  String get genericErrorWidgetAction;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
