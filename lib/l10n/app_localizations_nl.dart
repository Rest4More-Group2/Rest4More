// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appTitle => 'Rest For More';

  @override
  String get tabToday => 'Vandaag';

  @override
  String get tabMoments => 'Momenten';

  @override
  String get tabProgress => 'Voortgang';

  @override
  String get tabProfile => 'Profiel';

  @override
  String get progressNotAvailable => 'Voortgang is nog niet beschikbaar.';

  @override
  String get profileTitle => 'Profiel';

  @override
  String get profileSubtitle => 'Je instellingen en tags';

  @override
  String get nfcTagsTitle => 'NFC-tags';

  @override
  String get tagsPairPrompt =>
      'Koppel een tag om momenten met één tik te starten en te beëindigen.';

  @override
  String get tagsNonePaired => 'Nog geen tags gekoppeld.';

  @override
  String tagsPaired(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tags gekoppeld.',
      one: '1 tag gekoppeld.',
    );
    return '$_temp0';
  }

  @override
  String get manageTags => 'Tags beheren';

  @override
  String get languageTitle => 'Taal';

  @override
  String get languageSystem => 'Systeemstandaard';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageDutch => 'Nederlands';

  @override
  String get appBlocked => 'Deze app is geblokkeerd';

  @override
  String get openRestForMore => 'Open Rest For More';

  @override
  String get connectStartStep =>
      'Koppel onStartStep aan het scherm voor je rustsessie.';

  @override
  String get whyThisStep => 'Waarom deze stap?';

  @override
  String get gotIt => 'Begrepen';

  @override
  String dayOfTotal(int day, int total) {
    return 'DAG $day VAN $total';
  }

  @override
  String get startTodaysStep => 'Start de stap van vandaag';

  @override
  String get makeItSmaller => 'Maak het kleiner';

  @override
  String get todaysInvitation => 'UITNODIGING VAN VANDAAG';

  @override
  String quietMomentMinutes(int minutes) {
    return 'Rustmoment van $minutes minuten';
  }

  @override
  String dayIsDone(int day) {
    return 'Dag $day is voltooid.';
  }

  @override
  String get todaysStepDone => 'De stap van vandaag is klaar';

  @override
  String dayReadyTomorrow(int day) {
    return 'Dag $day staat morgen voor je klaar. Eén stap per dag is genoeg.';
  }

  @override
  String allStepsDone(int totalDays) {
    return 'Alle $totalDays stappen zijn gedaan';
  }

  @override
  String get ownRoutineContinues =>
      'Je eigen routine gaat verder. Houd de plek voor je telefoon, het moment zonder telefoon en de activiteit die het best bij je paste vast.';

  @override
  String get momentsSubtitle => 'Kies een plek voor bewuste rust';

  @override
  String get momentTagTitle => 'Tag';

  @override
  String get momentTagDescription =>
      'Leg je apps opzij met een tik op je tag en haal ze terug met dezelfde tik.';

  @override
  String get begin => 'Begin';

  @override
  String get back => 'Terug';

  @override
  String get continueLabel => 'Doorgaan';

  @override
  String get welcomeEyebrow => 'WELKOM BIJ REST FOR MORE';

  @override
  String get welcomeTitle => 'Een zorgvuldige weg naar\nbewuste rust';

  @override
  String get welcomeBody =>
      'Wij geloven dat productiviteit maar de helft is van het ritme van het leven. Laat ons je helpen om je telefoon weg te leggen, je gedachten te ordenen en persoonlijke ruimte te maken voor langzaam, diep herstel.';

  @override
  String get welcomeBenefit1 =>
      'Geen account nodig om je eigen routine te starten';

  @override
  String get welcomeBenefit2 =>
      'Een rustig, begeleid plan van 14 dagen dat stap voor stap opbouwt';

  @override
  String get getStarted => 'Aan de slag';

  @override
  String stepOfFive(int n) {
    return 'STAP $n VAN 5';
  }

  @override
  String get goalTitle => 'Waar wil je je op\nrichten?';

  @override
  String get goalPhoneTitle => 'Je telefoon eerder weglegen';

  @override
  String get goalPhoneDesc =>
      'Bouw een geruststellende grens tussen je scherm en je avondritme voor het slapen.';

  @override
  String get goalRoutineTitle => 'Een routine opbouwen';

  @override
  String get goalRoutineDesc =>
      'Maak kleine, voedende dagelijkse rituelen die je zenuwstelsel laten weten dat het mag herstellen.';

  @override
  String get goalSocialTitle => 'Minder social media gebruiken';

  @override
  String get goalSocialDesc =>
      'Stap weg van overprikkelende feeds en krijg je focus terug.';

  @override
  String get obstacleTitle => 'Wat staat je rust\nin de weg?';

  @override
  String get selectAllThatApply => 'Selecteer alles wat van toepassing is.';

  @override
  String get obstacleScrolling => 'Scrollen';

  @override
  String get obstacleAvailability => 'Bereikbaarheid';

  @override
  String get obstacleThoughts => 'Onrustige gedachten';

  @override
  String get obstaclePlanning => 'Plannen';

  @override
  String get obstacleAlarm => 'Telefoon als wekker';

  @override
  String get obstacleNoRoutine => 'Geen routine';

  @override
  String get rhythmTitle => 'Wanneer komt je dag\nmeestal tot rust?';

  @override
  String get rhythmIntro =>
      'Vertel ons ongeveer wanneer je energie begint weg te zakken. We stemmen je rustplan af op je natuurlijke ritme.';

  @override
  String get rhythmEarlyTitle => '20:00 – 22:00 uur';

  @override
  String get rhythmEarlyDesc => 'Ik begin meestal vroeg af te bouwen.';

  @override
  String get rhythmMidTitle => '22:00 – 00:00 uur';

  @override
  String get rhythmMidDesc => 'Mijn avonden duren meestal wat langer.';

  @override
  String get rhythmLateTitle => 'Na middernacht';

  @override
  String get rhythmLateDesc => 'Ik bouw meestal pas laat in de nacht af.';

  @override
  String get activitiesTitle => 'Welke soort activiteiten\nspreekt je aan?';

  @override
  String get activitiesIntro =>
      'Kies de rustgevende activiteiten die bij je passen. Je kunt er meer dan één kiezen.';

  @override
  String get activityQuietTitle => 'Rustmomenten';

  @override
  String get activityQuietDesc =>
      'Kom tot rust met een paar vredige minuten weg van je scherm.';

  @override
  String get activityReadingTitle => 'Lezen op papier';

  @override
  String get activityReadingDesc =>
      'Leg je telefoon weg en neem de tijd voor een echt boek.';

  @override
  String get activityBreathingTitle => 'Ademhalingsroutines voor de avond';

  @override
  String get activityBreathingDesc =>
      'Gebruik eenvoudige ademhalingsoefeningen om lichaam en geest tot rust te brengen.';

  @override
  String get finalStep => 'LAATSTE STAP';

  @override
  String get reminderTitle => 'Wil je een\ndagelijkse herinnering?';

  @override
  String get reminderIntro =>
      'Een zachte herinnering helpt je ruimte te maken voor rust, zonder druk.';

  @override
  String get dailyReminder => 'Dagelijkse herinnering';

  @override
  String get oneGentleReminder => 'Elke dag één zachte herinnering';

  @override
  String get reminderTime => 'Tijdstip van herinnering';

  @override
  String get done => 'Klaar';

  @override
  String get maybeLater => 'Misschien later';

  @override
  String get whyWeChoseThis => 'Waarom we dit voor je kozen';

  @override
  String dayRange(int from, int to) {
    return 'Dag $from–$to';
  }

  @override
  String get planTitle => 'Dit is jouw\npersoonlijke plan';

  @override
  String get planIntro =>
      'Een rustig plan van 14 dagen, afgestemd op je doelen, ritme en favoriete activiteiten.';

  @override
  String get startYourPlan => 'Start je plan';

  @override
  String get adjustPlanSettings => 'Planinstellingen aanpassen';

  @override
  String dayWithTitle(int day, String title) {
    return 'Dag $day: $title';
  }

  @override
  String phaseN(int n) {
    return 'FASE $n';
  }

  @override
  String get phase1Title => 'Maak wat ruimte';

  @override
  String get phase1Desc =>
      'Begin klein door wat afstand te creëren tussen jou en je telefoon.';

  @override
  String get phase1Item1 => 'Leg je telefoon 10 minuten weg';

  @override
  String get phase1Item2 => 'Neem één rustmoment';

  @override
  String get phase1Item3 => 'Merk op hoe je avond aanvoelt';

  @override
  String get phase2Title => 'Bouw je ritme op';

  @override
  String get phase2Desc =>
      'Maak van je eerste kleine stappen een eenvoudige avondroutine.';

  @override
  String get phase2Item1 => 'Begin eerder met afbouwen';

  @override
  String get phase2Item2 => 'Kies een activiteit zonder scherm';

  @override
  String get phase2Item3 => 'Herhaal je avondroutine';

  @override
  String get phase3Title => 'Maak het van jou';

  @override
  String get phase3Desc =>
      'Versterk de gewoontes die het best werken voor jou en je rust.';

  @override
  String get phase3Item1 => 'Houd je favoriete routine vast';

  @override
  String get phase3Item2 => 'Kijk terug op wat het meest hielp';

  @override
  String get phase3Item3 => 'Bereid je voor op het leven na dag 14';

  @override
  String get adjustSaveFailed =>
      'Je wijzigingen konden niet worden opgeslagen. Probeer het opnieuw.';

  @override
  String get reviewChanges => 'Wijzigingen bekijken';

  @override
  String get keepCurrentPlan => 'Mijn huidige plan houden';

  @override
  String get confirmChanges => 'Wijzigingen bevestigen';

  @override
  String get keepEditing => 'Verder aanpassen';

  @override
  String get adjustEyebrow => 'PAS JE PLAN AAN';

  @override
  String get adjustTitle => 'Laat het plan\nbij je passen';

  @override
  String get adjustIntro =>
      'Pas alleen aan wat niet past. Je andere antwoorden blijven zoals ze zijn, dus je hoeft niet opnieuw te beginnen.';

  @override
  String get stepSizeQuestion => 'Hoe groot moet elke stap zijn?';

  @override
  String get standardSteps => 'Standaardstappen';

  @override
  String get standardStepsDesc =>
      'De volledige versie van de stap van elke dag.';

  @override
  String get smallerSteps => 'Kleinere stappen';

  @override
  String get smallerStepsDesc =>
      'Een lichtere versie van elke stap. Hij telt even zwaar mee en je houdt alle 14 dagen.';

  @override
  String get yourGoal => 'Jouw doel';

  @override
  String get obstacleQuestion => 'Wat staat je het meest in de weg?';

  @override
  String get calmActivity => 'Rustige activiteit';

  @override
  String get reviewYourChanges => 'Bekijk je wijzigingen';

  @override
  String get nothingSavedUntilConfirm =>
      'Er wordt niets opgeslagen voordat je bevestigt.';

  @override
  String get adjustRunningStepSize =>
      'De komende dagen krijgen de nieuwe stapgrootte. Dagen die je al deed blijven zoals ze zijn.';

  @override
  String get adjustRunningNewPlan =>
      'Je nieuwe plan wordt je actieve plan en begint bij dag 1. Wat je al deed blijft bewaard.';

  @override
  String get yourFirstDays => 'Je eerste dagen';

  @override
  String get momentFocusTitle => 'Focus';

  @override
  String get momentFocusDescription =>
      'Maak je hoofd leeg om je te richten op één rustige taak.';

  @override
  String get momentFocusPill => 'Een rustige plek';

  @override
  String get momentFocusHeading => 'Kom tot rust in het moment';

  @override
  String get momentFocusQuote => 'Eén ding, met volle aandacht.';

  @override
  String get momentFocusButton => 'Start Focus';

  @override
  String get momentFocusStep1 => 'Kies één betekenisvolle taak.';

  @override
  String get momentFocusStep2 =>
      'Laat je adem tot rust komen in drie langzame tellen.';

  @override
  String get momentFocusStep3 =>
      'Keer rustig terug zodra je aandacht afdwaalt.';

  @override
  String get momentReadingTitle => 'Lezen';

  @override
  String get momentReadingDescription => 'Houd afleiding weg terwijl je leest.';

  @override
  String get momentReadingPill => 'Eén pagina tegelijk';

  @override
  String get momentReadingHeading => 'Kom tot rust in het moment';

  @override
  String get momentReadingQuote => 'Eén pagina, met volle aandacht.';

  @override
  String get momentReadingButton => 'Start met lezen';

  @override
  String get momentReadingStep1 =>
      'Kies het boek of artikel dat je wilt lezen.';

  @override
  String get momentReadingStep2 =>
      'Laat je schouders zakken en adem langzaam uit.';

  @override
  String get momentReadingStep3 =>
      'Als je gedachten afdwalen, ga terug naar de volgende regel.';

  @override
  String get momentEveningTitle => 'Avond';

  @override
  String get momentEveningDescription =>
      'Bouw af en leg je telefoon weg voor het slapen.';

  @override
  String get momentEveningPill => 'Een zachte landing';

  @override
  String get momentEveningHeading => 'Sluit de dag af';

  @override
  String get momentEveningQuote => 'De dag mag eindigen.';

  @override
  String get momentEveningButton => 'Plan je avond';

  @override
  String get momentEveningStep1 => 'Kies wanneer je in bed wilt liggen.';

  @override
  String get momentEveningStep2 =>
      'Bepaal wat je avond nodig heeft en in welke volgorde.';

  @override
  String get momentEveningStep3 =>
      'Laat je telefoon rusten terwijl je afbouwt.';

  @override
  String get momentMorningTitle => 'Ochtend';

  @override
  String get momentMorningDescription =>
      'Begin de dag voordat je telefoon dat doet.';

  @override
  String get momentMorningPill => 'Een rustige start';

  @override
  String get momentMorningHeading => 'Begin de dag';

  @override
  String get momentMorningQuote => 'Je ochtend is eerst van jou.';

  @override
  String get momentMorningButton => 'Plan je ochtend';

  @override
  String get momentMorningStep1 => 'Kies wanneer je wakker wordt.';

  @override
  String get momentMorningStep2 =>
      'Kies wat je ochtend nodig heeft vóór je telefoon.';

  @override
  String get momentMorningStep3 =>
      'Je telefoon komt terug als je ochtend klaar is.';

  @override
  String get aGentleReminder => 'EEN ZACHTE HERINNERING';

  @override
  String get backToMoments => 'Terug naar Momenten';

  @override
  String durationMinutes(int m) {
    return '$m min';
  }

  @override
  String durationHours(int h) {
    return '$h u';
  }

  @override
  String durationHoursMinutes(int h, String m) {
    return '$h u $m min';
  }

  @override
  String get eveningEndAtBedtime => 'Op bedtijd';

  @override
  String get eveningEndAtNextScan => 'Bij de volgende scan';

  @override
  String get blockingStartsHere => 'Blokkeren begint hier.';

  @override
  String get saveEvening => 'Avond opslaan';

  @override
  String get eveningSubtitle => 'Kies je bedtijd. Daar rekenen we vanaf terug.';

  @override
  String get bedtimePerDay => 'Bedtijd per dag';

  @override
  String get bedtimeNote =>
      'Een bedtijd tussen 00:00 en 05:59 hoort bij de avond ervoor, dus een vrijdagavond kan eindigen op zaterdag om 00:30.';

  @override
  String get eveningAfterMidnight => 'Na middernacht';

  @override
  String get yourEvening => 'Jouw avond';

  @override
  String get yourEveningNote =>
      'Je avond begint op tijd om elke stap voor bedtijd te passen. Je telefoon weglegen komt eerst.';

  @override
  String get reminders => 'Herinneringen';

  @override
  String get headsUpBefore => 'Waarschuwing voordat je avond begint';

  @override
  String minutesShort(int v) {
    return '$v min';
  }

  @override
  String get secondReminder =>
      'Tweede herinnering als je nog niet bent begonnen';

  @override
  String get off => 'Uit';

  @override
  String afterMinutes(int v) {
    return 'Na $v min';
  }

  @override
  String get remindersNote =>
      'Herinneringen zijn lokale meldingen. De app kan het vragen, maar kan je niet dwingen je telefoon weg te leggen, en de stille modus of Focus-modus van je telefoon kan ze nog dempen.';

  @override
  String get whenBlockingEnds => 'Wanneer het blokkeren stopt';

  @override
  String get strictOvernight =>
      'Strikt overnacht: het blokkeren blijft aan tot je scant. Een timer beëindigt het niet voor je.';

  @override
  String get liftsAtBedtime => 'Het blokkeren stopt vanzelf op bedtijd.';

  @override
  String yourWeekdayEvening(String day) {
    return 'Jouw ${day}avond';
  }

  @override
  String get headsUp => 'Waarschuwing';

  @override
  String get headsUpDetail => 'Een herinnering dat je avond zo begint.';

  @override
  String get bedtime => 'Bedtijd';

  @override
  String get bedtimeBlockingEnds => 'Bedtijd · blokkeren stopt';

  @override
  String get blockingStaysUntilScan =>
      'Het blokkeren blijft tot je volgende scan.';

  @override
  String get saveMorning => 'Ochtend opslaan';

  @override
  String get startMorningNow => 'Start ochtend nu';

  @override
  String get startEveningNow => 'Start avond nu';

  @override
  String get startingRoutine => 'Starten…';

  @override
  String get wakeUpTimePerDay => 'Wektijd per dag';

  @override
  String get wakeUpNote =>
      'Dit is niet je wekker. De app kan niet bij de wekker van je telefoon, dus stel daar dezelfde tijd in. Je ochtend begint op de tijd die je hier kiest.';

  @override
  String get yourMorning => 'Jouw ochtend';

  @override
  String get yourMorningNote =>
      'Alles wat je doet voordat je telefoon terugkomt. Je telefoon is geen stap. Het is wat erna komt.';

  @override
  String yourWeekdayMorning(String day) {
    return 'Jouw ${day}ochtend';
  }

  @override
  String get timerOnlyNote =>
      'Alleen timer: apps worden vanzelf ontgrendeld als je stappen klaar zijn. Dit is geen strikte blokkade.';

  @override
  String get timesFollowClock =>
      'Tijden volgen de klok en tijdzone van je telefoon.';

  @override
  String get phoneIsBack => 'Je telefoon is terug';

  @override
  String get appsUnlock => 'Apps worden ontgrendeld.';

  @override
  String couldNotSaveMoment(String name) {
    return 'Je $name kon niet worden opgeslagen. Probeer het opnieuw.';
  }

  @override
  String momentSaved(String name) {
    return '$name opgeslagen';
  }

  @override
  String get couldNotLoad => 'Laden mislukt. Probeer opnieuw';

  @override
  String get appsToBlock => 'Apps om te blokkeren';

  @override
  String get noAppsChosen => 'Nog geen apps gekozen.';

  @override
  String get appsChosen => 'Apps gekozen.';

  @override
  String appsChosenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps gekozen.',
      one: '1 app gekozen.',
    );
    return '$_temp0';
  }

  @override
  String onlyUsedFor(String name) {
    return 'Alleen gebruikt voor $name. De andere momenten houden hun eigen keuze.';
  }

  @override
  String get change => 'Wijzigen';

  @override
  String get chooseApps => 'Apps kiezen';

  @override
  String get nfcOff =>
      'NFC staat uit. Zet het aan in de instellingen van je telefoon.';

  @override
  String get nfcUnsupported => 'Dit apparaat ondersteunt geen NFC.';

  @override
  String get holdNearTagToEnd => 'Houd je iPhone bij je tag om te beëindigen';

  @override
  String get holdNearTagToBegin => 'Houd je iPhone bij je tag om te beginnen';

  @override
  String scanningStopped(String message) {
    return 'Scannen gestopt: $message';
  }

  @override
  String get notYourTag => 'Dit is geen van je gekoppelde tags.';

  @override
  String get couldNotReadTag =>
      'Deze tag kon niet worden gelezen. Probeer het opnieuw.';

  @override
  String get couldNotStartScanning => 'Scannen kon niet worden gestart.';

  @override
  String get waitingForTag => 'Wachten op tag…';

  @override
  String get pairTagFirst => 'Koppel eerst een tag';

  @override
  String get scanTagToEnd => 'Scan tag om te beëindigen';

  @override
  String get scanTagToBegin => 'Scan tag om te beginnen';

  @override
  String get tagMomentDescription =>
      'Leg je apps opzij met een tik en haal ze terug met dezelfde tag.';

  @override
  String get tagMomentEyebrow => 'TAGMOMENT';

  @override
  String get statusChecking => 'Controleren';

  @override
  String get statusActive => 'Actief';

  @override
  String get statusNotActive => 'Niet actief';

  @override
  String get tagActiveBody =>
      'Je apps staan opzij. Alleen je tag kan dit moment beëindigen.';

  @override
  String get tagReadyBody =>
      'Klaar als jij het bent. Scan je tag om je apps opzij te zetten.';

  @override
  String get tagPairBody => 'Koppel een tag om dit moment te gebruiken.';

  @override
  String get chooseAppsToSetAside => 'Kies apps om opzij te zetten';

  @override
  String get howItWorks => 'Hoe het werkt';

  @override
  String get tagStep1 => 'Kies de apps die je opzij wilt zetten.';

  @override
  String get tagStep2 => 'Scan je tag om te beginnen.';

  @override
  String get tagStep3 => 'Scan dezelfde tag opnieuw om te beëindigen.';

  @override
  String get tagQuote => 'Leg het neer. Pak het op wanneer jij dat kiest.';

  @override
  String get sessionFocusSubtitle =>
      'Kies hoe lang en wat je uit de weg wilt houden.';

  @override
  String get sessionReadingSubtitle =>
      'Kies hoe lang je wilt lezen en wat stil blijft.';

  @override
  String get startFocus => 'Start Focus';

  @override
  String get startReading => 'Start met lezen';

  @override
  String get presetQuick => 'Kort';

  @override
  String get presetStandard => 'Standaard';

  @override
  String get presetDeep => 'Diep';

  @override
  String get presetShort => 'Kort';

  @override
  String get presetChapter => 'Hoofdstuk';

  @override
  String get presetLong => 'Lang';

  @override
  String get presetCustom => 'Eigen keuze';

  @override
  String get howLong => 'Hoe lang';

  @override
  String endsAfterMinutes(int minutes) {
    return 'Eindigt na $minutes minuten. Eerder stoppen vraagt eerst om bevestiging en wordt vastgelegd als eerder gestopt.';
  }

  @override
  String get fewerMinutes => 'Minder minuten';

  @override
  String get moreMinutes => 'Meer minuten';

  @override
  String get endSessionEarlyTitle => 'Deze sessie eerder beëindigen?';

  @override
  String get endSessionEarlyBody =>
      'Je apps worden nu ontgrendeld. Deze sessie wordt vastgelegd als eerder gestopt.';

  @override
  String get keepGoing => 'Ga door';

  @override
  String get endEarly => 'Eerder stoppen';

  @override
  String get sessionTitle => 'Sessie';

  @override
  String get sessionStartBlockFailed =>
      'We konden je apps niet opzij zetten, dus er is niets gestart. Controleer of blokkeren is toegestaan voor Rest For More en probeer het opnieuw.';

  @override
  String get sessionStartFailed =>
      'Er ging iets mis bij het starten. Probeer het opnieuw.';

  @override
  String get sessionEndFailed =>
      'Er ging iets mis bij het beëindigen. Probeer het opnieuw.';

  @override
  String get appsStillSetAsideTryAgain =>
      'Je apps staan nog opzij. Probeer het opnieuw.';

  @override
  String get settingAppsAside => 'Je apps worden opzij gezet…';

  @override
  String get bringingAppsBack => 'Je apps worden teruggezet…';

  @override
  String timeLeft(String time) {
    return '$time over';
  }

  @override
  String appsSetAsideUntil(String time) {
    return 'Je apps staan opzij tot $time.';
  }

  @override
  String get sessionEnded => 'Sessie beëindigd';

  @override
  String get wellDone => 'Goed gedaan';

  @override
  String get sessionEndedEarlyBody =>
      'Je apps zijn terug. Dat is prima. Begin opnieuw wanneer je wilt.';

  @override
  String get sessionCompleteBody => 'Je tijd is om en je apps zijn terug.';

  @override
  String get somethingWentWrong => 'Er ging iets mis.';

  @override
  String get appsStillSetAside => 'Je apps staan nog opzij';

  @override
  String get releaseFailedBody =>
      'De sessie is voorbij, maar we konden je apps niet terugzetten. Probeer het opnieuw of open Help als het blijft gebeuren.';

  @override
  String get needAnApp => 'Heb je een app nodig?';

  @override
  String get tryAgain => 'Opnieuw proberen';

  @override
  String get unblockFailed =>
      'We konden dit nu niet deblokkeren. Probeer het opnieuw.';

  @override
  String get cancelKeepBlocked => 'Annuleren en geblokkeerd houden';

  @override
  String get whichAppNeeded => 'Welke app heb je nodig?';

  @override
  String get onlyOneOpens =>
      'Alleen de app die je kiest gaat open, en maar voor even.';

  @override
  String get couldNotReadBlocked =>
      'Je geblokkeerde apps konden niet worden gelezen.';

  @override
  String get nothingBlocked => 'Er is nu niets geblokkeerd.';

  @override
  String get howLongNeed => 'Hoe lang heb je het echt nodig?';

  @override
  String get minutesToUnblock => 'Minuten om te deblokkeren';

  @override
  String minutesCount(int n) {
    return '$n minuten';
  }

  @override
  String minuteUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'minuten',
      one: 'minuut',
    );
    return '$_temp0';
  }

  @override
  String appsAvailableUntil(String time) {
    return 'Je apps zijn beschikbaar tot $time.';
  }

  @override
  String nameAvailableUntil(String name, String time) {
    return '$name is beschikbaar tot $time.';
  }

  @override
  String get unblocking => 'Deblokkeren…';

  @override
  String get unblock => 'Deblokkeren';

  @override
  String get unblocked => 'Gedeblokkeerd';

  @override
  String appsNowAvailable(String time) {
    return 'Je apps zijn beschikbaar tot $time. Ze gaan vanzelf weer op slot.';
  }

  @override
  String appNowAvailable(String name, String time) {
    return '$name is beschikbaar tot $time. De app gaat vanzelf weer op slot.';
  }

  @override
  String openApp(String name) {
    return 'Open $name';
  }

  @override
  String get notNow => 'Niet nu';

  @override
  String get youCanContinueNow => 'Je kunt nu doorgaan.';

  @override
  String get takeMomentBreathe => 'Neem even de tijd om adem te halen';

  @override
  String get wheneverReady => 'Wanneer je er klaar voor bent.';

  @override
  String get needOrReachedFor =>
      'Heb je dit echt nodig, of greep je er automatisch naar?';

  @override
  String get pauseFinished => 'Pauze klaar';

  @override
  String get pauseInProgress => 'Pauze bezig, een paar seconden';

  @override
  String get stopMomentTitle => 'Dit moment stoppen?';

  @override
  String get dailyStepUnfinished => 'Je dagelijkse stap blijft onafgerond.';

  @override
  String get stopMoment => 'Moment stoppen';

  @override
  String get useStopHint =>
      'Gebruik Stop om dit moment te beëindigen, of verlaat de app om het door te laten lopen.';

  @override
  String quietMomentHyphen(int minutes) {
    return 'Rustmoment van $minutes minuten';
  }

  @override
  String get littleSpaceWellDone => 'Even ruimte voor jezelf. Goed gedaan.';

  @override
  String get fewMinutesAway => 'Neem een paar minuten afstand van je telefoon.';

  @override
  String get finishDailyStep => 'Dagelijkse stap afronden';

  @override
  String get stop => 'Stop';

  @override
  String get start => 'Start';

  @override
  String get shortOnTime =>
      'Weinig tijd of energie? Dat is oké. Je kunt nog steeds een kleine stap zetten.';

  @override
  String get originalOption => 'OORSPRONKELIJKE OPTIE';

  @override
  String get recommendedAlternative => 'AANBEVOLEN ALTERNATIEF';

  @override
  String startMinuteVersion(int minutes) {
    return 'Start de versie van $minutes minuten';
  }

  @override
  String keepMinuteVersion(int minutes) {
    return 'Houd de versie van $minutes minuten';
  }

  @override
  String get keepOriginal => 'Houd het origineel';

  @override
  String get save => 'Opslaan';

  @override
  String get cancel => 'Annuleren';

  @override
  String saveWithCount(int count) {
    return 'Opslaan · $count geselecteerd';
  }

  @override
  String get searchApps => 'Apps zoeken';

  @override
  String get couldNotReadApps => 'Je apps konden niet worden gelezen.';

  @override
  String appsForMoment(String name) {
    return 'Apps voor $name';
  }

  @override
  String get couldNotSaveApps =>
      'Je apps konden niet worden opgeslagen. Probeer het opnieuw.';

  @override
  String saveAppsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps opslaan',
      one: '1 app opslaan',
    );
    return '$_temp0';
  }

  @override
  String get chooseApps2 => 'Apps kiezen';

  @override
  String get pickAppsToSetAside => 'Kies de apps die je opzij wilt zetten.';

  @override
  String appsWillBeSetAside(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps worden opzij gezet.',
      one: '1 app wordt opzij gezet.',
    );
    return '$_temp0';
  }

  @override
  String get androidOnlyList =>
      'Apps kiezen uit deze lijst kan alleen op Android.';

  @override
  String get noAppsFound => 'Geen apps gevonden.';

  @override
  String get allowAccessibility => 'Toegankelijkheid toestaan';

  @override
  String get accessibilityBody =>
      'Om je apps opzij te zetten, moet de toegankelijkheidsservice van Rest4More aan staan. Die merkt alleen op welke app opent, zodat hij voor de apps die je koos kan gaan staan.';

  @override
  String get inSettings => 'In Instellingen';

  @override
  String get accStep1 => 'Open Geïnstalleerde apps of Gedownloade apps.';

  @override
  String get accStep2 => 'Kies Rest4More.';

  @override
  String get accStep3 => 'Zet hem aan en bevestig.';

  @override
  String get openSettings => 'Instellingen openen';

  @override
  String get accessIsOff => 'Toegang staat uit';

  @override
  String get screenTimeAccess => 'Toegang tot Schermtijd';

  @override
  String get allowScreenTimeInSettings =>
      'Sta toegang tot Schermtijd toe in Instellingen en kom dan terug om je apps te kiezen.';

  @override
  String get screenTimeNeeded =>
      'Rest4More heeft toegang tot Schermtijd nodig om je gekozen apps opzij te zetten. Je keuzes blijven op deze telefoon.';

  @override
  String get allowAccess => 'Toegang toestaan';

  @override
  String get couldNotLoadTags => 'Je tags konden niet worden geladen.';

  @override
  String get couldNotRemoveTag => 'De tag kon niet worden verwijderd.';

  @override
  String get holdNearTag => 'Houd je iPhone bij de tag';

  @override
  String get tagNoLink => 'Deze tag bevat geen Rest4More-link.';

  @override
  String get tagAdded => 'Tag toegevoegd.';

  @override
  String get addTag => 'Tag toevoegen';

  @override
  String get pairTagOnce =>
      'Koppel een tag één keer. Daarna start of beëindigt een tik je Tagmoment.';

  @override
  String get holdPhoneAgainstTag =>
      'Houd je telefoon tegen de tag die je wilt toevoegen.';

  @override
  String get noTagsAddOne =>
      'Nog geen tags gekoppeld. Voeg er een toe om te beginnen.';

  @override
  String tagNumber(int n) {
    return 'Tag $n';
  }

  @override
  String get renameTag => 'Tag hernoemen';

  @override
  String get couldNotRenameTag => 'Kon de tag niet hernoemen.';

  @override
  String get removeTag => 'Tag verwijderen';

  @override
  String get noStepsYet => 'Nog geen stappen. Voeg de eerste toe.';

  @override
  String get editStep => 'Stap bewerken';

  @override
  String get newStep => 'Nieuwe stap';

  @override
  String get addAStep => 'Een stap toevoegen';

  @override
  String get yourOwnStep => 'Je eigen stap';

  @override
  String totalDuration(String duration) {
    return 'Totaal $duration';
  }

  @override
  String get addStep => 'Stap toevoegen';

  @override
  String stepSemantics(String title, String duration) {
    return '$title, $duration. Tik om te bewerken.';
  }

  @override
  String removeStep(String title) {
    return '$title verwijderen';
  }

  @override
  String get stepName => 'Naam';

  @override
  String get shorter => 'Korter';

  @override
  String get longer => 'Langer';

  @override
  String get openAppFailed => 'Er ging iets mis bij het openen van de app.';

  @override
  String get phraseReadingActivity => 'een paar pagina’s lezen';

  @override
  String get phraseReadingMaterial => 'je boek';

  @override
  String get phraseQuietActivity => 'een paar minuten rustig zitten';

  @override
  String get phraseQuietMaterial => 'een comfortabele plek om te zitten';

  @override
  String get phraseBreathingActivity => 'een paar minuten rustig ademhalen';

  @override
  String get phraseBreathingMaterial => 'een rustige hoek';

  @override
  String get phrasePreparationActivity => 'je voorbereiden op morgen';

  @override
  String get phrasePreparationMaterial => 'wat je morgen nodig hebt';

  @override
  String get phraseDefaultActivity => 'een rustige activiteit naar keuze';

  @override
  String get phraseDefaultMaterial => 'wat je ervoor nodig hebt';

  @override
  String get planDefaultAnchor => 'je gebruikelijke avondroutine';

  @override
  String get planContextRestnest =>
      'Gebruik je RestNest als vaste plek voor je telefoon.';

  @override
  String get planContextNoRestnest =>
      'Kies een vaste plek voor je telefoon; een RestNest is niet nodig.';

  @override
  String get planCardOn =>
      'Gebruik je gekoppelde kaart wanneer kaartfunctionaliteit op dit apparaat beschikbaar is.';

  @override
  String get planCardOff =>
      'Start handmatig; fysiek vrijgeven met een kaart kan niet zonder kaart.';

  @override
  String planWhyThis(String goal, String obstacle) {
    return 'Dit past bij je doel “$goal” en je gekozen obstakel: $obstacle.';
  }

  @override
  String get planTimingRegular => 'Gebruik je gekozen tijdstip van de dag.';

  @override
  String get planTimingOther =>
      'Kijk of je gekozen tijd vandaag past; gebruik anders je activiteitenanker.';

  @override
  String get obstaclePhraseScrolling => 'scrollen';

  @override
  String get obstaclePhraseAvailability => 'bereikbaar blijven';

  @override
  String get obstaclePhraseThoughts => 'onrustige gedachten';

  @override
  String get obstaclePhrasePlanning => 'plannen';

  @override
  String get obstaclePhraseAlarm => 'je telefoon als wekker gebruiken';

  @override
  String get obstaclePhraseNoRoutine => 'nog geen routine hebben';

  @override
  String planPreviewReason(String goal, String obstacle) {
    return 'Gekozen voor je doel “$goal” en je grootste obstakel: $obstacle.';
  }

  @override
  String get planDisclaimer =>
      'Dit plan is een suggestie op basis van je antwoorden, geen medisch advies. Het kan geen betere slaap beloven en je kunt het aanpassen wanneer je wilt.';

  @override
  String get goalEffectPhone =>
      'Elke dag heeft één stap die in de avond wat meer afstand tussen jou en je telefoon brengt.';

  @override
  String get goalEffectRoutine =>
      'Elke dag voegt één klein, herhaalbaar onderdeel aan je avond toe, zodat het langzaam een routine wordt.';

  @override
  String get goalEffectSocial =>
      'Elke dag helpt je één automatische check op te merken en te kiezen wat je in plaats daarvan doet.';

  @override
  String get goalEffectDefault => 'Elke dag heeft één stap richting je doel.';

  @override
  String get reasonYourGoal => 'Jouw doel';

  @override
  String get reasonObstacle => 'Wat je in de weg zit';

  @override
  String reasonObstacleText(String tip) {
    return 'Dat heb je ons verteld, dus bij elke stap hoort een tip daarvoor: $tip';
  }

  @override
  String get reasonRhythm => 'Jouw ritme';

  @override
  String get reasonRhythmVariable =>
      'Je dagen zijn niet altijd hetzelfde, dus elke stap is gekoppeld aan een moment in je dag in plaats van aan een vast uur.';

  @override
  String reasonRhythmWindow(String window) {
    return 'Je bouwt meestal $window af, dus de stappen zijn bedoeld voor dat deel van je avond.';
  }

  @override
  String get windDownEarly => 'tussen 20:00 en 22:00 uur';

  @override
  String get windDownMid => 'tussen 22:00 uur en middernacht';

  @override
  String get windDownLate => 'na middernacht';

  @override
  String get reasonAnchor => 'Jouw vaste moment';

  @override
  String reasonAnchorText(String anchor) {
    return 'Stappen beginnen na iets wat je al doet: $anchor.';
  }

  @override
  String get reasonEnjoy => 'Waar je van geniet';

  @override
  String reasonEnjoyText(String activity) {
    return 'Je koos “$activity”, dus dat is het rustige alternatief in je stappen.';
  }

  @override
  String get reasonStepSize => 'Stapgrootte';

  @override
  String get reasonStepSizeSmaller =>
      'Je koos kleinere stappen. Ze tellen even zwaar mee en je kunt ze later groter maken als je wilt.';

  @override
  String get reasonStepSizeStandard =>
      'Als een stap te groot voelt, kun je op elk moment overstappen op een kleinere versie.';

  @override
  String get reasonProducts => 'Jouw producten';

  @override
  String get productRestnest =>
      'Je RestNest wordt gebruikt als plek voor je telefoon.';

  @override
  String get productCard =>
      'Je kunt een moment starten en beëindigen met je kaart.';

  @override
  String get changeGoal => 'Doel';

  @override
  String get notChosen => 'Niet gekozen';

  @override
  String get greetingMorning => 'Goedemorgen';

  @override
  String get greetingAfternoon => 'Goedemiddag';

  @override
  String get greetingEvening => 'Goedenavond';

  @override
  String get progressLoadError => 'Voortgang kon niet worden geladen.';

  @override
  String get progressMoments => 'Momenten';

  @override
  String get progressNoMoments =>
      'Nog geen afgeronde momenten. Ze verschijnen hier zodra je er een afrondt.';

  @override
  String get progressMomentsCompleted => 'afgerond in totaal';

  @override
  String get progressLast7Days => 'in de afgelopen 7 dagen';

  @override
  String get progressInTotal => 'in totaal';

  @override
  String progressDaysWithMoment(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dagen met een moment',
      one: 'dag met een moment',
    );
    return '$_temp0';
  }

  @override
  String get progressPlannedVsActual => 'Gepland tegenover werkelijk';

  @override
  String progressActualOfPlannedValue(int actual, int planned) {
    return '$actual van $planned min';
  }

  @override
  String get progressActualOfPlanned => 'werkelijke van geplande tijd';

  @override
  String progressCountOfTotal(int count, int total) {
    return '$count van $total';
  }

  @override
  String get progressFullLength => 'duurden de volledige geplande tijd';

  @override
  String get progressDailySteps => 'Dagelijkse stappen';

  @override
  String get progressNoPlan => 'Nog geen plan gestart.';

  @override
  String get progressStepsDone => 'stappen gedaan';

  @override
  String get progressStatusDone => 'gedaan';

  @override
  String get progressStatusSkipped => 'overgeslagen';

  @override
  String get progressStatusOpen => 'open';

  @override
  String get progressLegendSwapped => 'omgewisseld voor een kortere stap';

  @override
  String progressDayStatus(int day, String status) {
    return 'Dag $day: $status';
  }

  @override
  String progressDayStatusSwapped(int day, String status) {
    return 'Dag $day: $status, omgewisseld';
  }

  @override
  String progressDayNoMoment(String date) {
    return '$date: geen moment';
  }

  @override
  String progressDayMoments(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count momenten',
      one: '1 moment',
    );
    return '$date: $_temp0';
  }

  @override
  String get progressPhoneAway => 'Telefoon weg';

  @override
  String get progressNoBlocked => 'Nog geen geblokkeerde tijd.';

  @override
  String get progressBlockedTotal => 'apps in totaal geblokkeerd';

  @override
  String get setTimeForAllDays => 'Stel de tijd in voor alle dagen';

  @override
  String get couldNotSaveEvening =>
      'Avond opslaan is niet gelukt. Probeer het opnieuw.';

  @override
  String get couldNotSaveMorning =>
      'Ochtend opslaan is niet gelukt. Probeer het opnieuw.';

  @override
  String get blockStartFailed =>
      'Blokkeren starten is niet gelukt. Controleer de rechten en probeer het opnieuw.';

  @override
  String get strictEveningActive =>
      'Je apps staan opzij. In de strikte modus blijft blokkeren aan tot je volgende NFC-scan, ook als je dit scherm verlaat.';

  @override
  String get scanNfcToEnd => 'Scan NFC om te stoppen';

  @override
  String get nfcScanTitle => 'NFC-tag scannen';

  @override
  String get nfcChecking => 'NFC controleren...';

  @override
  String get nfcDisabled =>
      'NFC staat uit. Zet het aan in de instellingen van je telefoon en kom terug.';

  @override
  String get nfcHoldToUnblock =>
      'Houd je telefoon tegen een NFC-tag om je apps te deblokkeren';

  @override
  String get nfcHoldToBlock =>
      'Houd je telefoon tegen een NFC-tag om je apps te blokkeren';

  @override
  String get nfcChangeFailed =>
      'Blokkeren wijzigen is niet gelukt. Probeer het opnieuw.';

  @override
  String get notifAllowTitle => 'Meldingen toestaan?';

  @override
  String notifAllowBody(String time) {
    return 'Om je dagelijkse herinnering om $time te sturen, heeft Rest4More toestemming nodig voor meldingen. Je telefoon vraagt daar straks om.\n\nHerinneringen zijn optioneel. Als je nee zegt, kun je nog steeds alles in de app gebruiken.';
  }

  @override
  String get notifDeniedTitle => 'Voorlopig geen herinneringen';

  @override
  String get notifDeniedBody =>
      'Geen probleem. Je kunt Rest4More gewoon gebruiken, je krijgt alleen geen dagelijkse herinnering.\n\nAls je je bedenkt, kun je meldingen voor Rest4More toestaan in de instellingen van je telefoon.';

  @override
  String get notifBlockedTitle => 'Meldingen staan uit';

  @override
  String get notifBlockedBody =>
      'Rest4More mag op deze telefoon geen meldingen sturen, dus we kunnen je dagelijkse herinnering niet sturen.\n\nJe kunt meldingen toestaan in de instellingen, of doorgaan zonder herinneringen. Al het andere in de app werkt hetzelfde.';

  @override
  String get notifContinueWithout => 'Doorgaan zonder herinneringen';

  @override
  String get dailyReminderTitle => 'Dagelijkse herinnering';

  @override
  String get dailyReminderSubtitle =>
      'Een zacht duwtje voor je dagelijkse stap';

  @override
  String get reminderTimeLabel => 'Tijd van de herinnering';

  @override
  String get reminderOnNote =>
      'Eén herinnering per dag op dit tijdstip. Op dagen dat je je stap al hebt gedaan, houden we ons stil.';

  @override
  String get reminderOffNote =>
      'Herinneringen staan uit. Je kunt alles in de app ook zonder gebruiken.';

  @override
  String get unblockedLockingSoonChip => 'BINNENKORT DICHT';

  @override
  String get unblockedAvailableChip => 'APPS BESCHIKBAAR';

  @override
  String get unblockedAlmostTime => 'Bijna tijd';

  @override
  String get unblockedTitle => 'Apps ontgrendeld';

  @override
  String get unblockedLockSoonSemantics =>
      'Apps vergrendelen over minder dan een minuut';

  @override
  String unblockedLockAgainIn(String duration) {
    return 'Apps vergrendelen weer over $duration';
  }

  @override
  String get unblockedLockSoonNote =>
      'Apps vergrendelen over minder dan een minuut.';

  @override
  String unblockedAppsLockAgainAt(String time) {
    return 'Je apps vergrendelen weer om $time.';
  }

  @override
  String unblockedAppLocksAgainAt(String name, String time) {
    return '$name vergrendelt weer om $time.';
  }

  @override
  String get unblockedBlocking => 'Blokkeren…';

  @override
  String get unblockedBlockAgain => 'Apps weer blokkeren';

  @override
  String get unblockedBlockNoteSession =>
      'Blokkeert je apps nu en laat je focustimer verder lopen.';

  @override
  String get unblockedBlockNote => 'Blokkeert je apps nu.';

  @override
  String get unblockedRelockFailed =>
      'We konden je apps nu niet blokkeren. Probeer het opnieuw.';

  @override
  String get unblockedTimerPaused => 'Focustimer gepauzeerd';

  @override
  String unblockedPausedSemantics(String name, String duration) {
    return 'Focustimer gepauzeerd. $name, nog $duration';
  }

  @override
  String unblockedPausedRemaining(String name, String clock) {
    return '$name · nog $clock';
  }

  @override
  String get endEarlyCloseTooltip => 'Sluiten en doorgaan';

  @override
  String get endEarlyReadyTitle => 'Klaar wanneer jij het bent';

  @override
  String get endEarlyReadyBody =>
      'Wil je deze sessie eerder beëindigen, of doorgaan?';

  @override
  String get endEarlyWaitBody =>
      'Heb je dit nodig, of greep je er automatisch naar?';

  @override
  String get endEarlyLogged =>
      'Eerder stoppen wordt vastgelegd als een gestopte sessie.';

  @override
  String endEarlyUnlockAfter(int seconds) {
    return 'De knoppen gaan open na $seconds seconden.';
  }

  @override
  String get endEarlyChooseNow => 'Je kunt nu kiezen.';

  @override
  String endEarlyChooseIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'seconden',
      one: 'seconde',
    );
    return 'Je kunt over $seconds $_temp0 kiezen. Tot die tijd zijn de knoppen uitgeschakeld.';
  }

  @override
  String endEarlyChooseInShort(int seconds) {
    return 'Je kunt over $seconds s kiezen';
  }

  @override
  String get endSessionButton => 'Sessie beëindigen';

  @override
  String get sessionOvertimeBody =>
      'Je geplande tijd is voorbij. Je apps blijven opzij gezet tot je de sessie beëindigt.';

  @override
  String get sessionOvertimeHint =>
      'Je kunt je sessie beëindigen wanneer je er klaar voor bent.';

  @override
  String sessionEndNotifTitle(String name) {
    return '$name-tijd is voorbij';
  }

  @override
  String get sessionEndNotifBody =>
      'Je hebt ruimte voor jezelf gemaakt. Kom terug wanneer je er klaar voor bent.';

  @override
  String get pickerNotSavedStale =>
      'Er is niets opgeslagen. Stop de app en start hem opnieuw zodat de nieuwe kiezer wordt gebouwd (hot reload is niet genoeg).';

  @override
  String get progressTabThisWeek => 'Deze week';

  @override
  String get progressTabPatterns => 'Patronen';

  @override
  String get progressPreviousWeek => 'Vorige week';

  @override
  String get progressNextWeek => 'Volgende week';

  @override
  String get progressYourWeek => 'Jouw week';

  @override
  String get progressFirstWeekEmpty =>
      'Je week vult zich na je eerste moment. Start er een vanuit Momenten wanneer je wilt.';

  @override
  String get progressWeekEmpty => 'Geen momenten deze week.';

  @override
  String progressWinMoreCompleted(int count, int more) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count momenten afgerond',
      one: '1 moment afgerond',
    );
    return '$_temp0 — $more meer dan vorige week.';
  }

  @override
  String progressWinMoreProtected(String duration, String more) {
    return '$duration beschermd — $more meer dan vorige week.';
  }

  @override
  String progressWinFewerEarly(int fewer) {
    String _temp0 = intl.Intl.pluralLogic(
      fewer,
      locale: localeName,
      other: '$fewer keer minder',
      one: '1 keer minder',
    );
    return '$_temp0 eerder gestopt dan vorige week.';
  }

  @override
  String progressWinCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Je hebt deze week $count momenten afgerond.',
      one: 'Je hebt deze week een moment afgerond.',
    );
    return '$_temp0';
  }

  @override
  String get progressMomentsCompletedLabel => 'momenten afgerond';

  @override
  String get progressProtectedTime => 'beschermde tijd';

  @override
  String get progressSessionTime => 'sessietijd';

  @override
  String get progressSessionTimeNoBlocking => 'sessietijd zonder blokkeren';

  @override
  String get progressEndedEarlyLabel => 'eerder gestopt';

  @override
  String get progressMinutesPerDay => 'Minuten per dag';

  @override
  String get progressLegendCompleted => 'afgerond';

  @override
  String get progressLegendEndedEarly => 'eerder gestopt';

  @override
  String progressBarSemantics(String day, int completed, int early) {
    return '$day: $completed min afgerond, $early min eerder gestopt';
  }

  @override
  String get progressSentenceNoneEarly =>
      'Deze week stopte geen enkel moment eerder.';

  @override
  String progressSentenceAllEarly(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count vroege stops waren $when.',
      two: 'Beide vroege stops waren $when.',
      one: 'De ene vroege stop was $when.',
    );
    return '$_temp0';
  }

  @override
  String progressEarlyOfTotal(int count, int total, String when) {
    return '$count van de $total vroege stops waren $when.';
  }

  @override
  String progressWhenBefore(String time) {
    return 'voor $time';
  }

  @override
  String progressWhenBetween(String start, String end) {
    return 'tussen $start en $end';
  }

  @override
  String progressWhenAfter(String time) {
    return 'na $time';
  }

  @override
  String progressBucketBefore(String time) {
    return 'Voor $time';
  }

  @override
  String progressBucketBetween(String start, String end) {
    return '$start – $end';
  }

  @override
  String progressBucketAfter(String time) {
    return 'Na $time';
  }

  @override
  String get progressSeePatterns => 'Bekijk patronen';

  @override
  String get progressComparedLastWeek => 'Vergeleken met vorige week';

  @override
  String get progressComparedLast4Weeks => 'Vergeleken met de 4 weken ervoor';

  @override
  String get progressCompareMoments => 'Momenten afgerond';

  @override
  String get progressCompareProtected => 'Beschermde tijd';

  @override
  String get progressCompareSession => 'Sessietijd';

  @override
  String get progressCompareEnded => 'Eerder gestopt';

  @override
  String progressCompareThisWeek(String now, String before) {
    return '$now deze week · $before vorige week';
  }

  @override
  String progressCompareThatWeek(String now, String before) {
    return '$now die week · $before de week ervoor';
  }

  @override
  String progressCompare4Weeks(String now, String before) {
    return '$now in deze 4 weken · $before in de 4 ervoor';
  }

  @override
  String get progressToggleLastWeek => 'Vorige week';

  @override
  String get progressToggleLast4Weeks => 'Laatste 4 weken';

  @override
  String get progressNoChange => 'gelijk';

  @override
  String get progressBlockedThisWeek => 'apps geblokkeerd deze week';

  @override
  String get progressBlockedThatWeek => 'apps geblokkeerd die week';

  @override
  String get progressBlockedSource =>
      'Bron: blokkeren stond aan tijdens je momenten.';

  @override
  String progressPatternsBasis(int moments, int early) {
    return 'Laatste 4 weken · op basis van $moments momenten, $early eerder gestopt';
  }

  @override
  String get progressInsightTitle => 'Iets wat ons opviel';

  @override
  String get progressInsightLaterBody =>
      'Wat eerder beginnen met afbouwen kan het makkelijker maken om je avondmoment af te maken.';

  @override
  String get progressInsightFirstBody =>
      'Het begin van je avond lijkt het lastigst. Een korter eerste moment kan helpen om door te gaan.';

  @override
  String progressInsightBeforeBody(String time) {
    return 'Deze stops zijn voordat je avond begint om $time. Begint je avond op een ander moment, dan kun je dat aanpassen.';
  }

  @override
  String progressInsightMoveReminder(String time) {
    return 'Herinnering naar $time';
  }

  @override
  String get progressInsightChangeEvening => 'Avondstart aanpassen';

  @override
  String get progressInsightNotNow => 'Niet nu';

  @override
  String progressReminderMoved(String time) {
    return 'Je dagelijkse herinnering staat nu op $time.';
  }

  @override
  String get progressWhenTitle => 'Wanneer momenten eerder stoppen';

  @override
  String progressWhenFooter(String time) {
    return 'De tijden volgen je avond, die begint om $time.';
  }

  @override
  String get progressChange => 'Aanpassen';

  @override
  String get progressChangeEveningTooltip =>
      'Aanpassen wanneer je avond begint';

  @override
  String progressBucketCount(String label, int count) {
    return '$label: $count';
  }

  @override
  String get progressWhyTitle => 'Waarom ze eerder stopten';

  @override
  String progressWhyFooter(int count, int total) {
    return '$count van de $total vroege stops hebben een reden. Je kunt de vraag altijd overslaan.';
  }

  @override
  String get progressWhyNone =>
      'Nog geen redenen. Je kunt er een kiezen als je een moment eerder stopt.';

  @override
  String get progressNoEarlyStops =>
      'In de laatste 4 weken stopte geen moment eerder.';

  @override
  String get progressWeekdayTitle => 'Afgeronde momenten per weekdag';

  @override
  String progressWeekdayRing(String day, int done, int total) {
    return '$day: $done van $total afgerond';
  }

  @override
  String progressWeekendHarder(int done, int total) {
    return 'In het weekend is het lastiger: $done van de $total weekendmomenten afgerond.';
  }

  @override
  String progressWeekendEasier(int done, int total) {
    return 'In het weekend gaat het goed: $done van de $total weekendmomenten afgerond.';
  }

  @override
  String progressLowDataTitle(int count) {
    return 'Patronen verschijnen na $count momenten';
  }

  @override
  String get progressLowDataBody =>
      'Met minder momenten kunnen percentages en patronen misleiden. Ga gewoon door — we laten je zien wanneer en waarom momenten eerder stoppen.';

  @override
  String progressLowDataCount(int count, int total) {
    return '$count van $total momenten tot nu toe';
  }

  @override
  String get endReasonTitle => 'Dit moment eerder stoppen?';

  @override
  String get endReasonStrictTitle => 'Je avond stopte eerder';

  @override
  String get endReasonBody =>
      'Wat gebeurde er? Dit is optioneel en helpt je Patronen.';

  @override
  String get endReasonCouldntSleep => 'Kon niet slapen';

  @override
  String get endReasonNeededPhone => 'Had mijn telefoon nodig';

  @override
  String get endReasonNotification => 'Een melding';

  @override
  String get endReasonJustWanted => 'Wilde het gewoon';

  @override
  String get endReasonOther => 'Iets anders';

  @override
  String get endReasonEnd => 'Moment stoppen';

  @override
  String get endReasonSave => 'Bewaren';

  @override
  String get endReasonSkip => 'Overslaan';

  @override
  String get endReasonPrivacy => 'Je antwoord blijft op deze telefoon.';

  @override
  String get nfcGuideOpen => 'Zo gebruik je je NFC-kaart';

  @override
  String get nfcGuideHeader => 'Uitleg NFC-kaart';

  @override
  String nfcGuideStepOf(int current, int total) {
    return '$current van $total';
  }

  @override
  String get nfcGuideBackToTags => 'Terug naar NFC-tags';

  @override
  String get nfcGuidePreviousStep => 'Vorige stap';

  @override
  String get nfcGuideContinue => 'Doorgaan';

  @override
  String get nfcGuideGotIt => 'Begrepen';

  @override
  String get nfcGuideHelpfulTip => 'Handige tip';

  @override
  String get nfcGuideHowItWorks => 'Zo werkt het';

  @override
  String get nfcGuideFollowSteps => 'Volg deze stappen';

  @override
  String get nfcGuideTitle1 => 'Maak kennis met je NFC-kaart';

  @override
  String get nfcGuideTitle2 => 'Koppel hem één keer';

  @override
  String get nfcGuideTitle3 => 'Start een Tagmoment';

  @override
  String get nfcGuideTitle4 => 'Beëindig je moment';

  @override
  String get nfcGuideSubtitle1 =>
      'Een kleine, tastbare herinnering om je telefoon weg te leggen.';

  @override
  String get nfcGuideSubtitle2 =>
      'Laat Rest4More je kaart herkennen voordat je hem gebruikt.';

  @override
  String get nfcGuideSubtitle3 =>
      'Kies je apps en scan daarna je gekoppelde kaart.';

  @override
  String get nfcGuideSubtitle4 =>
      'Scan dezelfde gekoppelde kaart als je klaar bent om te stoppen.';

  @override
  String get nfcGuideTip1 =>
      'NFC staat voor Near Field Communication. Je telefoon leest de kaart als je hem dichtbij houdt. Je hebt geen camera nodig.';

  @override
  String get nfcGuideTip2 =>
      'Waar de NFC-lezer zit, verschilt per telefoon. Gebeurt er niets? Beweeg de kaart dan langzaam langs de achterkant van je telefoon.';

  @override
  String get nfcGuideTip3 =>
      'Alleen kaarten die je hebt toegevoegd via Profiel → NFC-tags kun je gebruiken voor je Tagmoment.';

  @override
  String get nfcGuideTip4 =>
      'Bij strikte avondroutines kun je de routine zonder kaart starten, maar om het blokkeren te beëindigen heb je een NFC-scan nodig.';

  @override
  String get nfcGuideNeedHelp =>
      'Hulp nodig? Controleer of NFC aanstaat, houd de kaart stil en probeer een andere plek op de achterkant van je telefoon. De kaart moet al gekoppeld zijn aan Rest4More.';

  @override
  String get nfcGuide1aTitle => 'Een eenvoudig ritueel';

  @override
  String get nfcGuide1aBody =>
      'Koppel de kaart één keer en gebruik hem daarna bij Tagmomenten.';

  @override
  String get nfcGuide1bTitle => 'Een bewuste pauze';

  @override
  String get nfcGuide1bBody =>
      'Tik op je kaart als het tijd is om je apps opzij te leggen.';

  @override
  String get nfcGuide2aTitle => 'Open Profiel';

  @override
  String get nfcGuide2aBody => 'Kies NFC-tags en tik daarna op Tag toevoegen.';

  @override
  String get nfcGuide2bTitle => 'Houd je kaart dichtbij';

  @override
  String get nfcGuide2bBody => 'Houd hem bij de NFC-lezer van je telefoon.';

  @override
  String get nfcGuide2cTitle => 'Wacht op bevestiging';

  @override
  String get nfcGuide2cBody =>
      'Wacht tot Rest4More “Tag toegevoegd.” laat zien.';

  @override
  String get nfcGuide3aTitle => 'Open Momenten';

  @override
  String get nfcGuide3aBody =>
      'Kies Tag en selecteer de apps die je opzij wilt leggen.';

  @override
  String get nfcGuide3bTitle => 'Kies Scan tag om te beginnen';

  @override
  String get nfcGuide3bBody => 'Houd je gekoppelde kaart tegen je telefoon.';

  @override
  String get nfcGuide3cTitle => 'Begin je moment';

  @override
  String get nfcGuide3cBody =>
      'Rest4More start het Tagmoment na een geldige scan.';

  @override
  String get nfcGuide4aTitle => 'Kies Scan tag om te beëindigen';

  @override
  String get nfcGuide4aBody => 'Open je actieve Tagmoment.';

  @override
  String get nfcGuide4bTitle => 'Tik met je gekoppelde kaart';

  @override
  String get nfcGuide4bBody => 'Houd hem bij de NFC-lezer van je telefoon.';

  @override
  String get nfcGuide4cTitle => 'Rond bewust af';

  @override
  String get nfcGuide4cBody => 'Je Tagmoment eindigt na de geldige scan.';

  @override
  String get nfcGuideYourPhone => 'JOUW TELEFOON';

  @override
  String get nfcGuideHoldNearPhone => 'Houd bij je telefoon';

  @override
  String get nfcGuideTapToBegin => 'Tik om te beginnen';

  @override
  String get nfcGuideTapToFinish => 'Tik om te stoppen';

  @override
  String get nfcGuideOneGentleTap => 'Eén zachte tik';

  @override
  String get momentWindowTitle => 'Vast tijdvenster';

  @override
  String get momentWindowDescription =>
      'Zet je apps opzij voor de uren die je kiest, zoals werk of studie.';

  @override
  String get momentWindowPill => 'Jouw uren, beschermd';

  @override
  String get momentWindowHeading => 'Maak ruimte voor je uren';

  @override
  String get momentWindowStep1 => 'Kies wanneer je venster begint en eindigt.';

  @override
  String get momentWindowStep2 => 'Kies welke apps er tussendoor opzij gaan.';

  @override
  String get momentWindowStep3 =>
      'Neem een pauze met je tag als je er een nodig hebt.';

  @override
  String get momentWindowQuote => 'Focus is een plek waar je naar terug kunt.';

  @override
  String get momentWindowButton => 'Plan je venster';

  @override
  String get windowSubtitle =>
      'Kies een begin en een einde. Wij zetten je apps ertussen opzij.';

  @override
  String get saveWindow => 'Venster opslaan';

  @override
  String get windowOpenRunning => 'Lopend venster openen';

  @override
  String get windowNotifyTitle => 'Je vaste tijdvenster';

  @override
  String windowNotifyBodyBlocking(String start, String end) {
    return 'Van $start tot $end. Je apps staan opzij; tik je tag voor een pauze.';
  }

  @override
  String windowNotifyBodyBlockingNoTag(String start, String end) {
    return 'Van $start tot $end. Je apps staan opzij.';
  }

  @override
  String windowNotifyBody(String start, String end) {
    return 'Van $start tot $end.';
  }

  @override
  String windowTooShort(int minutes) {
    return 'Minstens $minutes minuten';
  }

  @override
  String get windowActionFailed =>
      'We konden je venster nu niet aanpassen. Probeer het opnieuw.';

  @override
  String get windowBlockTitle => 'Blokkeren';

  @override
  String get windowBlockLabel => 'Apps opzij zetten tijdens het venster';

  @override
  String get windowBlockOffNote =>
      'Zonder blokkeren herinnert het venster je alleen aan de start.';

  @override
  String get windowDaysTitle => 'Tijden per dag';

  @override
  String get windowDaysNote =>
      'Een einde voor het begin hoort bij de dag erna, dus een nachtdienst op vrijdag kan eindigen op zaterdag om 06:00.';

  @override
  String get windowEndsNextDay => 'Eindigt de dag erna';

  @override
  String get windowStartLabel => 'Begintijd';

  @override
  String get windowEndLabel => 'Eindtijd';

  @override
  String get windowNotifyLabel => 'Waarschuwing voordat je venster begint';

  @override
  String get windowNotifyAtStart => 'Bij de start';

  @override
  String get windowUseTagTitle => 'Je tag';

  @override
  String get windowUseTagLabel => 'Pauzeren met mijn tag';

  @override
  String get windowUseTagNote =>
      'Tik je tag tijdens het venster voor een pauze. Tik nog eens om de pauze eerder te beëindigen. Neem een pauze werkt ook zonder tag.';

  @override
  String get windowUseTagOffNote =>
      'Je tag doet niets met dit venster. Gebruik Neem een pauze in de app.';

  @override
  String get windowUseTagNoTags =>
      'Je hebt nog geen gekoppelde tag. Koppel er een bij het Tag-moment om ermee te pauzeren.';

  @override
  String get windowTagTipTitle => 'Waar ligt je tag?';

  @override
  String get windowTagTipBody =>
      'Een tag op je bureau maakt een pauze een kort loopje. Eén in de keuken maakt van elke pauze een echte pauze.';

  @override
  String yourWeekdayWindow(String day) {
    return 'Jouw venster op $day';
  }

  @override
  String get windowHeadsUpDetail => 'Een herinnering dat je venster zo begint.';

  @override
  String get windowStarts => 'Venster begint';

  @override
  String get windowEnds => 'Venster eindigt';

  @override
  String get windowEndsBlockingEnds => 'Venster eindigt · blokkeren stopt';

  @override
  String get windowNoNext => 'Deze week geen venster gepland.';

  @override
  String windowNext(String day, String start, String end) {
    return 'Volgende: $day $start – $end';
  }

  @override
  String windowRangeLine(String range) {
    return 'Venster $range';
  }

  @override
  String windowStatusRunning(String end) {
    return 'Je venster loopt tot $end.';
  }

  @override
  String windowStatusPaused(String time) {
    return 'Je pauze duurt tot $time.';
  }

  @override
  String windowStoppedBody(String end) {
    return 'Je apps zijn beschikbaar tot $end. Het volgende venster begint zoals gepland.';
  }

  @override
  String get windowStartAgain => 'Apps weer opzij zetten';

  @override
  String get windowOnBreak => 'Pauze';

  @override
  String windowPausesToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pauzes vandaag',
      one: '1 pauze vandaag',
    );
    return '$_temp0';
  }

  @override
  String get windowTakeBreak => 'Neem een pauze';

  @override
  String get windowOrTapTag => 'Of tik je tag.';

  @override
  String get windowScanToResume => 'Scan tag om de pauze te beëindigen';

  @override
  String get windowStopReadyBody =>
      'Wil je dit venster eerder stoppen, of doorgaan?';

  @override
  String get windowStopConfirm => 'Venster stoppen';

  @override
  String get windowStopBody =>
      'Je apps zijn beschikbaar tot het venster eindigt. Het volgende venster begint zoals gepland.';

  @override
  String get windowHoldTagToPause =>
      'Houd je iPhone bij je tag om je pauze te starten';

  @override
  String get windowHoldTagToResume =>
      'Houd je iPhone bij je tag om je pauze te beëindigen';

  @override
  String get windowBreakSheetTitle => 'Hoe lang pauze heb je nodig?';

  @override
  String get windowBreakSheetBodyTag =>
      'Je tikte je tag. Na de pauze vergrendelen je apps vanzelf weer.';

  @override
  String get windowBreakLengthLabel => 'Minuten pauze';

  @override
  String get windowStartBreak => 'Pauze starten';

  @override
  String get windowStartingBreak => 'Starten…';

  @override
  String get windowBreakScanTag => 'Scan tag om te starten';

  @override
  String get windowBreakWithoutTag => 'Zonder tag';

  @override
  String get customMomentFallbackName => 'Mijn moment';

  @override
  String get customMomentPill => 'Mijn moment';

  @override
  String get yourMoments => 'Jouw momenten';

  @override
  String get createMomentTitle => 'Maak je eigen moment';

  @override
  String get createMomentHint =>
      'Kies een naam, een icoon en hoe lang het duurt.';

  @override
  String get newMomentTitle => 'Nieuw moment';

  @override
  String get editMomentTitle => 'Moment aanpassen';

  @override
  String get newMomentSubtitle =>
      'Maak een moment rond wat jou helpt tot rust te komen.';

  @override
  String get momentNameLabel => 'Naam';

  @override
  String get momentNameHint => 'bijv. Rustig na het studeren';

  @override
  String get momentNameRequired => 'Geef je moment een naam om het te bewaren.';

  @override
  String get momentDescriptionLabel => 'Omschrijving · optioneel';

  @override
  String get momentDescriptionHint => 'Waar is dit moment voor?';

  @override
  String get momentIconLabel => 'Icoon';

  @override
  String get momentIconSprout => 'Kiemplant';

  @override
  String get momentIconBook => 'Boek';

  @override
  String get momentIconMoon => 'Maan';

  @override
  String get momentIconSun => 'Zon';

  @override
  String get momentIconHeadphones => 'Koptelefoon';

  @override
  String get momentIconWind => 'Wind';

  @override
  String get customDurationNote =>
      'Elke duur van 1 minuut tot 2 uur. Tik om bij te stellen.';

  @override
  String get customMomentAppsNote => 'Alleen voor dit moment.';

  @override
  String get saveMoment => 'Moment bewaren';

  @override
  String get durationLabel => 'Duur';

  @override
  String get durationSheetTitle => 'Hoe lang?';

  @override
  String get durationSheetSubtitle => 'Scrol door de uren en minuten.';

  @override
  String durationSheetNote(String min, String max) {
    return 'Momenten duren van $min tot $max. Op $max staan de minuten vast op 00, zodat je niet voorbij de grens kunt kiezen.';
  }

  @override
  String durationSet(String duration) {
    return '$duration instellen';
  }

  @override
  String get durationWheelHours => 'Uren';

  @override
  String get durationWheelMinutes => 'Minuten';

  @override
  String endsAfterDuration(String duration) {
    return 'Eindigt na $duration. Eerder stoppen vraagt eerst om bevestiging en wordt vastgelegd als eerder gestopt.';
  }

  @override
  String get yourSetup => 'Jouw instellingen';

  @override
  String get appsBlockedLabel => 'Geblokkeerde apps';

  @override
  String get appsBlockedNone => 'Geen';

  @override
  String get editAction => 'Aanpassen';

  @override
  String get deleteAction => 'Verwijderen';

  @override
  String get startMoment => 'Moment starten';

  @override
  String deleteMomentTitle(String name) {
    return '“$name” verwijderen?';
  }

  @override
  String get deleteMomentBody =>
      'Dit verwijdert het moment en zijn instellingen. Sessies die je al deed blijven in Voortgang staan.';

  @override
  String get deleteMomentConfirm => 'Moment verwijderen';

  @override
  String get keepIt => 'Houden';

  @override
  String get discardChangesTitle => 'Wijzigingen weggooien?';

  @override
  String get discardChangesBody =>
      'Je wijzigingen aan dit moment worden niet bewaard.';

  @override
  String get discardAction => 'Weggooien';

  @override
  String appsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps',
      one: '1 app',
    );
    return '$_temp0';
  }

  @override
  String get appsBlockedChosen => 'Gekozen';
}
