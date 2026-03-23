import 'package:flutter_bloc/flutter_bloc.dart';
import 'app_localizations.dart';

class LocaleCubit extends Cubit<AppLocale> {
  LocaleCubit() : super(AppLocale.tr);

  void toggleLocale() {
    final newLocale = state == AppLocale.tr ? AppLocale.en : AppLocale.tr;
    AppLocalizations.setLocale(newLocale);
    emit(newLocale);
  }

  void setLocale(AppLocale locale) {
    AppLocalizations.setLocale(locale);
    emit(locale);
  }
}
