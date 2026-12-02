// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Croatian (`hr`).
class AppLocalizationsHr extends AppLocalizations {
  AppLocalizationsHr([String locale = 'hr']) : super(locale);

  @override
  String get appTitle => 'UniConnect';

  @override
  String get commonCancel => 'Odustani';

  @override
  String get commonRetry => 'Pokušaj ponovno';

  @override
  String get commonLoading => 'Učitavanje';

  @override
  String get commonComingSoonTitle => 'Uskoro';

  @override
  String get commonComingSoonMessage => 'Ovaj zaslon još nije dostupan.';

  @override
  String get commonPageNotFound => 'Stranica nije pronađena';

  @override
  String get errorTitle => 'Nešto je pošlo po zlu';

  @override
  String get errorNetwork => 'Provjerite internetsku vezu i pokušajte ponovno.';

  @override
  String get errorNotFound => 'Traženi sadržaj nije pronađen.';

  @override
  String get errorPermission => 'Nemate dopuštenje za ovu radnju.';

  @override
  String get errorUnexpected => 'Nešto je pošlo po zlu. Pokušajte ponovno.';

  @override
  String get loginSubtitle => 'Prijavite se za nastavak';

  @override
  String get loginEmailLabel => 'E-pošta';

  @override
  String get loginPasswordLabel => 'Lozinka';

  @override
  String get loginShowPassword => 'Prikaži lozinku';

  @override
  String get loginHidePassword => 'Sakrij lozinku';

  @override
  String get loginSubmit => 'Prijava';

  @override
  String get authErrorInvalidCredentials =>
      'Neispravna adresa e-pošte ili lozinka.';

  @override
  String get authErrorMissingCredentials => 'Unesite adresu e-pošte i lozinku.';

  @override
  String get authErrorUserDisabled =>
      'Ovaj je račun onemogućen. Obratite se administratoru.';

  @override
  String get authErrorTooManyAttempts =>
      'Previše pokušaja. Pričekajte trenutak i pokušajte ponovno.';

  @override
  String get authErrorSignIn => 'Prijava nije uspjela. Pokušajte ponovno.';

  @override
  String get authErrorSignOut => 'Odjava nije uspjela. Pokušajte ponovno.';

  @override
  String get logoutAction => 'Odjava';

  @override
  String get logoutDialogTitle => 'Odjaviti se?';

  @override
  String get logoutDialogMessage =>
      'Za korištenje aplikacije UniConnect morat ćete se ponovno prijaviti.';

  @override
  String get profileErrorNotFound =>
      'Vaš korisnički profil nije pronađen. Obratite se administratoru.';

  @override
  String get profileErrorInvalidRole =>
      'Vaš račun ima neispravnu ulogu. Obratite se administratoru.';

  @override
  String get profileErrorLoad =>
      'Učitavanje profila nije uspjelo. Pokušajte ponovno.';

  @override
  String get homeWelcome => 'Dobro došli u UniConnect';

  @override
  String homeRoleSpace(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'student': 'Studentski prostor',
      'professor': 'Profesorski prostor',
      'admin': 'Administratorski prostor',
      'other': 'Vaš prostor',
    });
    return '$_temp0';
  }

  @override
  String get homeErrorLoad =>
      'Učitavanje početnog zaslona nije uspjelo. Pokušajte ponovno.';

  @override
  String get homeItemStudentTimetableTitle => 'Vaš raspored';

  @override
  String get homeItemStudentTimetableDescription =>
      'Pregledajte ovotjedna predavanja i primajte obavijesti o promjenama.';

  @override
  String get homeItemStudentCheckInTitle => 'Evidencija dolaska';

  @override
  String get homeItemStudentCheckInDescription =>
      'Skenirajte QR kôd prikazan u predavaonici kako biste potvrdili dolazak.';

  @override
  String get homeItemStudentAttendanceTitle => 'Moja prisutnost';

  @override
  String get homeItemStudentAttendanceDescription =>
      'Pratite postotak prisutnosti na svakom kolegiju.';

  @override
  String get homeItemProfessorTimetableTitle => 'Vaš raspored nastave';

  @override
  String get homeItemProfessorTimetableDescription =>
      'Pregledajte nadolazeća predavanja i ažurirajte termine.';

  @override
  String get homeItemProfessorSessionTitle => 'Pokreni evidenciju prisutnosti';

  @override
  String get homeItemProfessorSessionDescription =>
      'Prikažite QR kôd kako bi studenti mogli evidentirati dolazak.';

  @override
  String get homeItemProfessorDashboardTitle => 'Prisutnost';

  @override
  String get homeItemProfessorDashboardDescription =>
      'Pregledajte statistiku prisutnosti na svojim kolegijima.';

  @override
  String get homeItemAdminCoursesTitle => 'Kolegiji';

  @override
  String get homeItemAdminCoursesDescription =>
      'Dodajte kolegije i dodijelite im profesore i studente.';

  @override
  String get homeItemAdminTimetableTitle => 'Raspored';

  @override
  String get homeItemAdminTimetableDescription =>
      'Upravljajte predavanjima i rasporedom nastave na sveučilištu.';

  @override
  String get homeItemAdminAttendanceTitle => 'Pregled prisutnosti';

  @override
  String get homeItemAdminAttendanceDescription =>
      'Pratite prisutnost na svim kolegijima.';

  @override
  String get timetableTitle => 'Raspored';

  @override
  String lectureTitle(String lectureId) {
    return 'Predavanje $lectureId';
  }

  @override
  String get attendanceSessionTitle => 'Evidencija prisutnosti';

  @override
  String get attendanceScanTitle => 'Skeniraj QR kôd';

  @override
  String get attendanceDashboardTitle => 'Statistika prisutnosti';

  @override
  String get myAttendanceTitle => 'Moja prisutnost';

  @override
  String get coursesTitle => 'Kolegiji';

  @override
  String get coursesAdd => 'Dodaj kolegij';

  @override
  String get coursesEmptyTitle => 'Još nema kolegija';

  @override
  String get coursesEmptyMessage => 'Dodajte prvi kolegij u katalog.';

  @override
  String coursesTileSubtitle(String code, String semester) {
    return '$code · $semester';
  }

  @override
  String coursesEditTooltip(String code) {
    return 'Uredi $code';
  }

  @override
  String coursesDeleteTooltip(String code) {
    return 'Izbriši $code';
  }

  @override
  String courseMembersTitle(String courseId) {
    return 'Članovi kolegija $courseId';
  }

  @override
  String get coursesDeleteDialogTitle => 'Izbrisati kolegij?';

  @override
  String coursesDeleteDialogMessage(String name, String code) {
    return 'Kolegij $name ($code) i svi upisi na njega bit će trajno izbrisani.';
  }

  @override
  String get coursesDeleteConfirm => 'Izbriši';

  @override
  String coursesDeleted(String code) {
    return 'Kolegij $code je izbrisan.';
  }

  @override
  String get coursesErrorLoad =>
      'Učitavanje kolegija nije uspjelo. Pokušajte ponovno.';

  @override
  String get coursesErrorCreate =>
      'Dodavanje kolegija nije uspjelo. Pokušajte ponovno.';

  @override
  String get coursesErrorSave =>
      'Spremanje kolegija nije uspjelo. Pokušajte ponovno.';

  @override
  String get coursesErrorDelete =>
      'Brisanje kolegija nije uspjelo. Pokušajte ponovno.';

  @override
  String get coursesErrorNotFound =>
      'Ovaj kolegij više ne postoji. Osvježite popis.';

  @override
  String get coursesErrorInvalid =>
      'Kolegij mora imati naziv, šifru i semestar.';

  @override
  String get coursesErrorCodeTaken => 'Kolegij s tom šifrom već postoji.';

  @override
  String get courseFormNewTitle => 'Novi kolegij';

  @override
  String get courseFormEditTitle => 'Uredi kolegij';

  @override
  String get courseFormNameLabel => 'Naziv';

  @override
  String get courseFormNameHint => 'Razvoj mobilnih aplikacija';

  @override
  String get courseFormCodeLabel => 'Šifra';

  @override
  String get courseFormCodeHint => 'CS302';

  @override
  String get courseFormSemesterLabel => 'Semestar';

  @override
  String courseFormSemesterCurrent(String semester) {
    return '$semester (trenutni)';
  }

  @override
  String get courseFormRequired => 'Obavezno polje';

  @override
  String get courseFormCreate => 'Dodaj';

  @override
  String get courseFormSave => 'Spremi';

  @override
  String semesterFall(String startYear, String endYear) {
    return 'Zimski semestar $startYear./$endYear.';
  }

  @override
  String semesterSpring(String startYear, String endYear) {
    return 'Ljetni semestar $startYear./$endYear.';
  }

  @override
  String get settingsTitle => 'Postavke';

  @override
  String get settingsLanguageTitle => 'Jezik';

  @override
  String get settingsLanguageSystem => 'Zadano u sustavu';

  @override
  String get settingsLanguageSystemSubtitle => 'Prati jezik vašeg uređaja';

  @override
  String get languageNameCroatian => 'Hrvatski';

  @override
  String get languageNameEnglish => 'English';
}
