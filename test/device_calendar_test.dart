import 'dart:io';

import 'package:device_calendar/device_calendar.dart';
import 'package:device_calendar/src/common/error_codes.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('plugins.builttoroam.com/device_calendar');
  var deviceCalendarPlugin = DeviceCalendarPlugin();

  final log = <MethodCall>[];

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      print('Calling channel method ${methodCall.method}');
      log.add(methodCall);

      return null;
    });

    log.clear();
  });

  test('HasPermissions_Returns_Successfully', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      return true;
    });

    final result = await deviceCalendarPlugin.hasPermissions();
    expect(result.isSuccess, true);
    expect(result.errors, isEmpty);
    expect(result.data, true);
  });

  test('RequestPermissions_Returns_Successfully', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      return true;
    });

    final result = await deviceCalendarPlugin.requestPermissions();
    expect(result.isSuccess, true);
    expect(result.errors, isEmpty);
    expect(result.data, true);
  });

  test('RetrieveCalendars_Returns_Successfully', () async {
    const fakeCalendarName = 'fakeCalendarName';
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      return '[{"id":"1","isReadOnly":false,"name":"$fakeCalendarName"}]';
    });

    final result = await deviceCalendarPlugin.retrieveCalendars();
    expect(result.isSuccess, true);
    expect(result.errors, isEmpty);
    expect(result.data, isNotNull);
    expect(result.data, isNotEmpty);
    expect(result.data?[0].name, fakeCalendarName);
  });

  test('RetrieveEvents_CalendarId_IsRequired', () async {
    const String? calendarId = null;
    const params = RetrieveEventsParams();

    final result =
        await deviceCalendarPlugin.retrieveEvents(calendarId, params);
    expect(result.isSuccess, false);
    expect(result.errors.length, greaterThan(0));
    expect(result.errors[0].errorCode, equals(ErrorCodes.invalidArguments));
  });

  test('DeleteEvent_CalendarId_IsRequired', () async {
    const String? calendarId = null;
    const eventId = 'fakeEventId';

    final result = await deviceCalendarPlugin.deleteEvent(calendarId, eventId);
    expect(result.isSuccess, false);
    expect(result.errors.length, greaterThan(0));
    expect(result.errors[0].errorCode, equals(ErrorCodes.invalidArguments));
  });

  test('DeleteEvent_EventId_IsRequired', () async {
    const calendarId = 'fakeCalendarId';
    const String? eventId = null;

    final result = await deviceCalendarPlugin.deleteEvent(calendarId, eventId);
    expect(result.isSuccess, false);
    expect(result.errors.length, greaterThan(0));
    expect(result.errors[0].errorCode, equals(ErrorCodes.invalidArguments));
  });

  test('DeleteEvent_PassesArguments_Correctly', () async {
    const calendarId = 'fakeCalendarId';
    const eventId = 'fakeEventId';

    await deviceCalendarPlugin.deleteEvent(calendarId, eventId);
    expect(log, <Matcher>[
      isMethodCall('deleteEvent', arguments: <String, dynamic>{
        'calendarId': calendarId,
        'eventId': eventId
      })
    ]);
  });

  test('DeleteEventOccurrence_PassesArguments_Correctly', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      log.add(methodCall);
      return true;
    });

    final result = await deviceCalendarPlugin.deleteEventOccurrence(
        'fakeCalendarId', 'fakeEventId', 1797336000000);
    expect(result.isSuccess, true);
    expect(result.data, true);
    expect(log, <Matcher>[
      isMethodCall('deleteEventOccurrence', arguments: <String, dynamic>{
        'calendarId': 'fakeCalendarId',
        'eventId': 'fakeEventId',
        'occurrenceStart': 1797336000000
      })
    ]);
  });

  test('DeleteEventOccurrence_Invalid_Arguments_Never_Reach_The_Channel',
      () async {
    final results = [
      await deviceCalendarPlugin.deleteEventOccurrence(null, 'event', 1),
      await deviceCalendarPlugin.deleteEventOccurrence('', 'event', 1),
      await deviceCalendarPlugin.deleteEventOccurrence('calendar', null, 1),
      await deviceCalendarPlugin.deleteEventOccurrence('calendar', '', 1),
      await deviceCalendarPlugin.deleteEventOccurrence(
          'calendar', 'event', null),
    ];

    for (final result in results) {
      expect(result.isSuccess, false);
      expect(result.errors, hasLength(1));
      expect(result.errors[0].errorCode, equals(ErrorCodes.invalidArguments));
    }
    expect(log, isEmpty);
  });

  test('DeleteEventOccurrence_Surfaces_The_Native_Error', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      throw PlatformException(
          code: '403', message: 'The event has an organizer or attendees');
    });

    final result = await deviceCalendarPlugin.deleteEventOccurrence(
        'fakeCalendarId', 'fakeEventId', 1797336000000);
    expect(result.isSuccess, false);
    expect(result.data, isNull);
    expect(result.errors, hasLength(1));
    expect(result.errors[0].errorCode, equals(ErrorCodes.platformSpecific));
    expect(result.errors[0].errorMessage, contains('Code: 403'));
    expect(result.errors[0].errorMessage, contains('organizer or attendees'));
  });

  test('MoveEventOccurrence_PassesArguments_Correctly', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      log.add(methodCall);
      return true;
    });

    final result = await deviceCalendarPlugin.moveEventOccurrence(
        'fakeCalendarId', 'fakeEventId', 1797336000000,
        newStartMillis: 1797422400000, newEndMillis: 1797426000000);
    expect(result.isSuccess, true);
    expect(result.data, true);
    expect(log, <Matcher>[
      isMethodCall('moveEventOccurrence', arguments: <String, dynamic>{
        'calendarId': 'fakeCalendarId',
        'eventId': 'fakeEventId',
        'occurrenceStart': 1797336000000,
        'newStart': 1797422400000,
        'newEnd': 1797426000000
      })
    ]);
  });

  test('MoveEventOccurrence_Zero_Length_Is_Allowed', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      log.add(methodCall);
      return true;
    });

    final result = await deviceCalendarPlugin.moveEventOccurrence(
        'fakeCalendarId', 'fakeEventId', 1,
        newStartMillis: 5, newEndMillis: 5);
    expect(result.isSuccess, true);
    expect(log, hasLength(1));
  });

  test('MoveEventOccurrence_Invalid_Arguments_Never_Reach_The_Channel',
      () async {
    final results = [
      await deviceCalendarPlugin.moveEventOccurrence(null, 'event', 1,
          newStartMillis: 2, newEndMillis: 3),
      await deviceCalendarPlugin.moveEventOccurrence('', 'event', 1,
          newStartMillis: 2, newEndMillis: 3),
      await deviceCalendarPlugin.moveEventOccurrence('calendar', null, 1,
          newStartMillis: 2, newEndMillis: 3),
      await deviceCalendarPlugin.moveEventOccurrence('calendar', '', 1,
          newStartMillis: 2, newEndMillis: 3),
      await deviceCalendarPlugin.moveEventOccurrence('calendar', 'event', 1,
          newStartMillis: 3, newEndMillis: 2),
    ];

    for (final result in results) {
      expect(result.isSuccess, false);
      expect(result.errors, hasLength(1));
      expect(result.errors[0].errorCode, equals(ErrorCodes.invalidArguments));
    }
    expect(log, isEmpty);
  });

  test('MoveEventOccurrence_Surfaces_The_Native_Error', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      throw PlatformException(
          code: '422',
          message:
              'The event with the ID fakeEventId repeats or belongs to a repeating series, so it was not moved');
    });

    final result = await deviceCalendarPlugin.moveEventOccurrence(
        'fakeCalendarId', 'fakeEventId', 1797336000000,
        newStartMillis: 1797422400000, newEndMillis: 1797426000000);
    expect(result.isSuccess, false);
    expect(result.data, isNull);
    expect(result.errors, hasLength(1));
    expect(result.errors[0].errorCode, equals(ErrorCodes.platformSpecific));
    expect(result.errors[0].errorMessage, contains('Code: 422'));
    expect(result.errors[0].errorMessage, contains('repeating series'));
  });

  test('CreateEvent_Arguments_Invalid', () async {
    const String? fakeCalendarId = null;
    final event = Event(fakeCalendarId);

    final result = await deviceCalendarPlugin.createOrUpdateEvent(event);
    expect(result!.isSuccess, false);
    expect(result.errors, isNotEmpty);
    expect(result.errors[0].errorCode, equals(ErrorCodes.invalidArguments));
  });

  test('CreateEvent_Returns_Successfully', () async {
    const fakeNewEventId = 'fakeNewEventId';
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      return fakeNewEventId;
    });

    const fakeCalendarId = 'fakeCalendarId';
    final event = Event(fakeCalendarId);
    event.title = 'fakeEventTitle';
    event.start = TZDateTime.now(local);
    event.end = event.start!.add(const Duration(hours: 1));

    final result = await deviceCalendarPlugin.createOrUpdateEvent(event);
    expect(result?.isSuccess, true);
    expect(result?.errors, isEmpty);
    expect(result?.data, isNotEmpty);
    expect(result?.data, fakeNewEventId);
  });

  test('UpdateEvent_Returns_Successfully', () async {
    const fakeNewEventId = 'fakeNewEventId';
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      final arguments = methodCall.arguments as Map<dynamic, dynamic>;
      if (!arguments.containsKey('eventId') || arguments['eventId'] == null) {
        return null;
      }

      return fakeNewEventId;
    });

    const fakeCalendarId = 'fakeCalendarId';
    final event = Event(fakeCalendarId);
    event.eventId = 'fakeEventId';
    event.title = 'fakeEventTitle';
    event.start = TZDateTime.now(local);
    event.end = event.start!.add(const Duration(hours: 1));

    final result = await deviceCalendarPlugin.createOrUpdateEvent(event);
    expect(result?.isSuccess, true);
    expect(result?.errors, isEmpty);
    expect(result?.data, isNotEmpty);
    expect(result?.data, fakeNewEventId);
  });

  test('Attendee_Serialises_Correctly', () async {
    final attendee = Attendee(
        name: 'Test Attendee',
        emailAddress: 'test@t.com',
        role: AttendeeRole.Required,
        isOrganiser: true);
    final stringAttendee = attendee.toJson();
    expect(stringAttendee, isNotNull);
    final newAttendee = Attendee.fromJson(stringAttendee);
    expect(newAttendee, isNotNull);
    expect(newAttendee.name, equals(attendee.name));
    expect(newAttendee.emailAddress, equals(attendee.emailAddress));
    expect(newAttendee.role, equals(attendee.role));
    expect(newAttendee.isOrganiser, equals(attendee.isOrganiser));
    // Tests run on the host. A Mac host is now a supported platform (macOS
    // shares the EventKit code and the attendee fields with iOS), so there the
    // details object exists, with no status because none was serialised. A
    // Linux host (CI) still gets none.
    if (Platform.isMacOS) {
      expect(newAttendee.iosAttendeeDetails, isNotNull);
      expect(newAttendee.iosAttendeeDetails!.attendanceStatus, isNull);
    } else {
      expect(newAttendee.iosAttendeeDetails, isNull);
    }
    expect(newAttendee.androidAttendeeDetails, isNull);
  });

  test('Event_Serializes_Correctly', () async {
    final startTime = TZDateTime(
        timeZoneDatabase.locations.entries.skip(20).first.value,
        1980,
        10,
        1,
        0,
        0,
        0);
    final endTime = TZDateTime(
        timeZoneDatabase.locations.entries.skip(21).first.value,
        1980,
        10,
        2,
        0,
        0,
        0);
    final attendee = Attendee(
        name: 'Test Attendee',
        emailAddress: 'test@t.com',
        role: AttendeeRole.Required,
        isOrganiser: true);
    final recurrence = RecurrenceRule(frequency: Frequency.daily);
    final reminder = Reminder(minutes: 10);
    var event = Event('calendarId',
        eventId: 'eventId',
        title: 'Test Event',
        start: startTime,
        location: 'Seattle, Washington',
        url: Uri.dataFromString('http://www.example.com'),
        end: endTime,
        attendees: [attendee],
        description: 'Test description',
        recurrenceRule: recurrence,
        reminders: [reminder],
        availability: Availability.Busy,
        status: EventStatus.Confirmed);
    event.updateEventColor(EventColor(0xffff00ff, 1));

    final stringEvent = event.toJson();
    expect(stringEvent, isNotNull);
    final newEvent = Event.fromJson(stringEvent);
    expect(newEvent, isNotNull);
    expect(newEvent.calendarId, equals(event.calendarId));
    expect(newEvent.eventId, equals(event.eventId));
    expect(newEvent.title, equals(event.title));
    expect(newEvent.start!.millisecondsSinceEpoch,
        equals(event.start!.millisecondsSinceEpoch));
    expect(newEvent.end!.millisecondsSinceEpoch,
        equals(event.end!.millisecondsSinceEpoch));
    expect(newEvent.description, equals(event.description));
    expect(newEvent.url, equals(event.url));
    expect(newEvent.location, equals(event.location));
    expect(newEvent.attendees, isNotNull);
    expect(newEvent.attendees?.length, equals(1));
    expect(newEvent.recurrenceRule, isNotNull);
    expect(newEvent.recurrenceRule?.frequency,
        equals(event.recurrenceRule?.frequency));
    expect(newEvent.reminders, isNotNull);
    expect(newEvent.reminders?.length, equals(1));
    expect(newEvent.availability, equals(event.availability));
    expect(newEvent.status, equals(event.status));
    expect(newEvent.color, equals(event.color));
    expect(newEvent.colorKey, equals(event.colorKey));
  });
  // The iOS side reports a series' end (RRULE UNTIL) as a UTC instant with a
  // `Z` suffix. It used to send a floating time rendered in the phone's current
  // zone, so the same series read back differently in every zone the phone
  // visited. Both shapes must still parse, and the Z form must come back as
  // that exact UTC instant.
  test('RecurrenceRule_Until_Parses_Utc_And_Floating', () async {
    Map<String, dynamic> nativeRule(String until) =>
        {'freq': 'WEEKLY', 'interval': 1, 'until': until, 'byday': <String>[]};

    final utc = Event.fromJson({
      'calendarId': 'calendarId',
      'eventId': 'eventId',
      'eventStartDate': 0,
      'eventEndDate': 3600000,
      'recurrenceRule': nativeRule('2027-05-24T19:30:00Z'),
    });
    expect(utc.recurrenceRule?.until, DateTime.utc(2027, 5, 24, 19, 30));
    //The string the app keys on reads the same in every zone.
    expect(utc.recurrenceRule.toString(), contains('UNTIL=20270524T193000'));

    final floating = Event.fromJson({
      'calendarId': 'calendarId',
      'eventId': 'eventId',
      'eventStartDate': 0,
      'eventEndDate': 3600000,
      'recurrenceRule': nativeRule('2027-05-24T12:30:00'),
    });
    expect(floating.recurrenceRule?.until, DateTime.utc(2027, 5, 24, 12, 30));

    //What goes back to native on create/update: the same instant, which the
    //native side reads as UTC with or without the suffix.
    expect(utc.toJson()['recurrenceRule']['until'], '2027-05-24T19:30:00');
  });

  // A native failure must arrive with its reason attached. This used to be
  // debugPrint-ed and dropped, so callers received a Result with no data and
  // no errors -- unable to tell the user anything beyond "it didn't work".
  test('PlatformException_Is_Reported_As_An_Error', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      throw PlatformException(
        code: ErrorCodes.generic.toString(),
        message: 'That account does not allow calendars to be added or removed',
      );
    });

    final result = await deviceCalendarPlugin.createCalendar('TaskIt');

    expect(result.isSuccess, false);
    expect(result.hasErrors, true);
    expect(result.errors.first.errorMessage,
        contains('does not allow calendars'));
  });

  test('PlatformException_Reason_Survives_For_Every_Method', () async {
    // Not just createCalendar: the same catch serves retrieveCalendars,
    // createOrUpdateEvent and deleteEvent, and all of them were silent.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      throw PlatformException(code: 'x', message: 'Calendar access denied');
    });

    final result = await deviceCalendarPlugin.retrieveCalendars();

    expect(result.hasErrors, true);
    expect(result.errors.first.errorMessage, contains('access denied'));
  });

  test('Event_ICalUID_RoundTrips_When_Present', () {
    final event = Event.fromJson(<String, dynamic>{
      'calendarId': 'calendarId',
      'eventId': '42',
      'eventTitle': 'Invite',
      'iCalUID': 'taskit-123@taskit.com',
    });
    expect(event.iCalUID, equals('taskit-123@taskit.com'));
    expect(event.eventId, equals('42'));

    final json = event.toJson();
    expect(json['iCalUID'], equals('taskit-123@taskit.com'));
    expect(Event.fromJson(json).iCalUID, equals('taskit-123@taskit.com'));
  });

  test('Event_ICalUID_Is_Null_When_Absent_Or_Empty', () {
    final absent = Event.fromJson(<String, dynamic>{
      'calendarId': 'calendarId',
      'eventId': '42',
    });
    expect(absent.iCalUID, isNull);
    expect(absent.toJson()['iCalUID'], isNull);
    expect(Event.fromJson(absent.toJson()).iCalUID, isNull);

    final empty = Event.fromJson(<String, dynamic>{
      'calendarId': 'calendarId',
      'eventId': '42',
      'iCalUID': '',
    });
    expect(empty.iCalUID, isNull);
  });

  test('CreateOrUpdateEvent_Does_Not_Send_ICalUID', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      log.add(methodCall);
      return 'fakeEventId';
    });

    final event = Event('fakeCalendarId', eventId: 'fakeEventId');
    event.title = 'fakeEventTitle';
    event.start = TZDateTime.now(local);
    event.end = event.start!.add(const Duration(hours: 1));
    event.iCalUID = 'taskit-step-45@taskit.com';

    final result = await deviceCalendarPlugin.createOrUpdateEvent(event);
    expect(result?.isSuccess, true);
    final args = log.last.arguments as Map;
    expect(args.containsKey('iCalUID'), isFalse);
    expect(args['eventId'], equals('fakeEventId'));
    // The caller's model is left untouched.
    expect(event.iCalUID, equals('taskit-step-45@taskit.com'));
  });
}
