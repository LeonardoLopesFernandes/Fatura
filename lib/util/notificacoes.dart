import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

const String _canalId = 'lembretes_fatura';
const String _canalNome = 'Lembretes de fatura';
const int _idLembreteDiario = 100;
const int _idVencimentos = 200;
const int _horaLembreteDiario = 9;

final FlutterLocalNotificationsPlugin _plugin =
    FlutterLocalNotificationsPlugin();

Future<void> inicializarNotificacoes() async {
  try {
    tz_data.initializeTimeZones();
    final fuso = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(fuso.identifier));
  } catch (_) {
    // Usa o fuso padrão do pacote se não for possível detectar o local.
  }
  try {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings);
  } catch (_) {}
}

Future<void> agendarLembretes(bool ativo) async {
  try {
    await _plugin.cancel(_idLembreteDiario);
    if (!ativo) return;
    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidImpl?.requestNotificationsPermission();
    final agora = tz.TZDateTime.now(tz.local);
    var horario = tz.TZDateTime(
      tz.local,
      agora.year,
      agora.month,
      agora.day,
      _horaLembreteDiario,
    );
    if (!horario.isAfter(agora)) {
      horario = horario.add(const Duration(days: 1));
    }
    await _plugin.zonedSchedule(
      _idLembreteDiario,
      'Lembretes de fatura',
      'Não esqueça de conferir as faturas do mês.',
      horario,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _canalId,
          _canalNome,
          channelDescription: 'Avisos sobre as faturas cadastradas',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  } catch (_) {}
}

Future<void> cancelarLembretes() => agendarLembretes(false);

Future<void> notificarVencimentos(List<String> linhas) async {
  try {
    if (linhas.isEmpty) return;
    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidImpl?.requestNotificationsPermission();
    await _plugin.show(
      _idVencimentos,
      'Vencimento próximo',
      linhas.join('\n'),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _canalId,
          _canalNome,
          channelDescription: 'Avisos sobre as faturas cadastradas',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          styleInformation: BigTextStyleInformation(''),
        ),
      ),
    );
  } catch (_) {}
}
