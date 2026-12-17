import EventKit
import Foundation

// One source file for both Apple platforms (pubspec `sharedDarwinSource: true`).
// EventKit itself is the same on iOS and macOS; what differs is the Flutter
// module, the colour class, and EventKitUI, which native macOS does not have.
#if os(iOS)
import EventKitUI
import Flutter
import UIKit
typealias PlatformColor = UIColor
#elseif os(macOS)
import AppKit
import FlutterMacOS
typealias PlatformColor = NSColor
#endif

extension Date {
    var millisecondsSinceEpoch: Double { return self.timeIntervalSince1970 * 1000.0 }
}

extension EKParticipant {
    var emailAddress: String? {
        return self.value(forKey: "emailAddress") as? String
    }
}

extension String {
    func match(_ regex: String) -> [[String]] {
        let nsString = self as NSString
        return (try? NSRegularExpression(pattern: regex, options: []))?.matches(in: self, options: [], range: NSMakeRange(0, nsString.length)).map { match in
            (0..<match.numberOfRanges).map { match.range(at: $0).location == NSNotFound ? "" : nsString.substring(with: match.range(at: $0)) }
        } ?? []
    }
}

// Exposed to Objective-C as `DeviceCalendarPlugin`, the pluginClass in
// pubspec.yaml, so GeneratedPluginRegistrant.m registers this class directly
// (`@import device_calendar;`). That replaced a three-line Objective-C shim
// (DeviceCalendarPlugin.h/.m) which only forwarded registerWithRegistrar: here:
// Swift Package Manager cannot compile Objective-C and Swift in one target, and
// the shim would have needed its own target importing this one's generated
// header, just to forward a single call.
//
// The Swift name is `DeviceCalendarPlugin` too, because the macOS registrant is
// Swift (GeneratedPluginRegistrant.swift calls `DeviceCalendarPlugin.register`)
// and so looks the class up by its Swift name, where iOS's Objective-C
// registrant uses the @objc one. The old Swift name survives as a typealias
// below.
@objc(DeviceCalendarPlugin)
public class DeviceCalendarPlugin: NSObject, FlutterPlugin {
    struct DeviceCalendar: Codable {
        let id: String
        let name: String
        let isReadOnly: Bool
        let isDefault: Bool
        let color: Int
        let accountName: String
        let accountType: String
    }

    struct Event: Codable {
        let eventId: String
        let calendarId: String
        let eventTitle: String
        let eventDescription: String?
        let eventStartDate: Int64
        let eventEndDate: Int64
        let eventStartTimeZone: String?
        let eventAllDay: Bool
        let attendees: [Attendee]
        let eventLocation: String?
        let eventURL: String?
        let recurrenceRule: RecurrenceRule?
        let organizer: Attendee?
        let reminders: [Reminder]
        let availability: Availability?
        let eventStatus: EventStatus?
        /// Read-only. The iCalendar (RFC 5545) UID, which on EventKit is
        /// `calendarItemExternalIdentifier` (the same value as `eventId`).
        let iCalUID: String?
    }

    struct RecurrenceRule: Codable {
        let freq: String
        let count: Int?
        let interval: Int
        let until: String?
        let byday: [String]?
        let bymonthday: [Int]?
        let byyearday: [Int]?
        let byweekno: [Int]?
        let bymonth: [Int]?
        let bysetpos: [Int]?
        let sourceRruleString: String?
    }

    struct Attendee: Codable {
        let name: String?
        let emailAddress: String
        let role: Int
        let attendanceStatus: Int
        let isCurrentUser: Bool
    }

    struct Reminder: Codable {
        let minutes: Int
    }

    enum Availability: String, Codable {
        case BUSY
        case FREE
        case TENTATIVE
        case UNAVAILABLE
    }

    enum EventStatus: String, Codable {
        case CONFIRMED
        case TENTATIVE
        case CANCELED
        case NONE
    }

    static let channelName = "plugins.builttoroam.com/device_calendar"
    let notFoundErrorCode = "404"
    let notAllowed = "405"
    let notSupportedErrorCode = "501"
    let eventModalNotSupportedOnMacMessage = "showiOSEventModal is not supported on macOS: EventKitUI's EKEventViewController does not exist there"
    let invalidArgumentErrorCode = "400"
    let eventHasParticipantsErrorCode = "403"
    let ambiguousEventErrorCode = "409"
    let eventRepeatsErrorCode = "422"
    let genericError = "500"
    let unauthorizedErrorCode = "401"
    let unauthorizedErrorMessage = "The user has not allowed this application to modify their calendar(s)"
    let calendarNotFoundErrorMessageFormat = "The calendar with the ID %@ could not be found"
    let calendarReadOnlyErrorMessageFormat = "Calendar with ID %@ is read-only"
    let eventNotFoundErrorMessageFormat = "The event with the ID %@ could not be found"
    let deleteOccurrenceInvalidArgumentsMessage = "Calendar ID, event ID and occurrence start are all required"
    let eventHasParticipantsErrorMessageFormat = "The event with the ID %@ has an organizer or attendees, so it was not deleted"
    let ambiguousEventErrorMessageFormat = "More than one occurrence matches the event ID %@, so nothing was deleted"
    let moveOccurrenceInvalidArgumentsMessage = "Calendar ID, event ID, occurrence start, new start and new end are all required, and the new end must not be before the new start"
    let moveEventHasParticipantsErrorMessageFormat = "The event with the ID %@ has an organizer or attendees, so it was not moved"
    let moveAmbiguousEventErrorMessageFormat = "More than one occurrence matches the event ID %@, so nothing was moved"
    let moveEventRepeatsErrorMessageFormat = "The event with the ID %@ repeats or belongs to a repeating series, so it was not moved"
    let eventStore = EKEventStore()
    let requestPermissionsMethod = "requestPermissions"
    let hasPermissionsMethod = "hasPermissions"
    let retrieveCalendarsMethod = "retrieveCalendars"
    let retrieveEventsMethod = "retrieveEvents"
    let retrieveSourcesMethod = "retrieveSources"
    let createOrUpdateEventMethod = "createOrUpdateEvent"
    let createCalendarMethod = "createCalendar"
    let deleteCalendarMethod = "deleteCalendar"
    let deleteEventMethod = "deleteEvent"
    let deleteEventInstanceMethod = "deleteEventInstance"
    let deleteEventOccurrenceMethod = "deleteEventOccurrence"
    let moveEventOccurrenceMethod = "moveEventOccurrence"
    let showEventModalMethod = "showiOSEventModal"
    let updateCalendarColor = "updateCalendarColor"
    let calendarIdArgument = "calendarId"
    let startDateArgument = "startDate"
    let endDateArgument = "endDate"
    let eventIdArgument = "eventId"
    let eventIdsArgument = "eventIds"
    let eventTitleArgument = "eventTitle"
    let eventDescriptionArgument = "eventDescription"
    let eventAllDayArgument = "eventAllDay"
    let eventStartDateArgument =  "eventStartDate"
    let eventEndDateArgument = "eventEndDate"
    let eventStartTimeZoneArgument = "eventStartTimeZone"
    let eventLocationArgument = "eventLocation"
    let eventURLArgument = "eventURL"
    let attendeesArgument = "attendees"
    let recurrenceRuleArgument = "recurrenceRule"
    let recurrenceFrequencyArgument = "freq"
    let countArgument = "count"
    let intervalArgument = "interval"
    let untilArgument = "until"
    let byWeekDaysArgument = "byday"
    let byMonthDaysArgument = "bymonthday"
    let byYearDaysArgument = "byyearday"
    let byWeeksArgument = "byweekno"
    let byMonthsArgument = "bymonth"
    let bySetPositionsArgument = "bysetpos"
    let dayArgument = "day"
    let occurrenceArgument = "occurrence"
    let nameArgument = "name"
    let emailAddressArgument = "emailAddress"
    let roleArgument = "role"
    let remindersArgument = "reminders"
    let minutesArgument = "minutes"
    let followingInstancesArgument = "followingInstances"
    let occurrenceStartArgument = "occurrenceStart"
    let newStartArgument = "newStart"
    let newEndArgument = "newEnd"
    let calendarNameArgument = "calendarName"
    let calendarColorArgument = "calendarColor"
    let availabilityArgument = "availability"
    let attendanceStatusArgument = "attendanceStatus"
    let eventStatusArgument = "eventStatus"
    let validFrequencyTypes = [EKRecurrenceFrequency.daily, EKRecurrenceFrequency.weekly, EKRecurrenceFrequency.monthly, EKRecurrenceFrequency.yearly]
    
    var flutterResult : FlutterResult?

    public static func register(with registrar: FlutterPluginRegistrar) {
        #if os(iOS)
        let messenger = registrar.messenger()
        #else
        let messenger = registrar.messenger
        #endif
        let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
        let instance = DeviceCalendarPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case requestPermissionsMethod:
            requestPermissions(result)
        case hasPermissionsMethod:
            hasPermissions(result)
        case retrieveCalendarsMethod:
            retrieveCalendars(result)
        case retrieveEventsMethod:
            retrieveEvents(call, result)
        case createOrUpdateEventMethod:
            createOrUpdateEvent(call, result)
        case deleteEventMethod:
            deleteEvent(call, result)
        case deleteEventInstanceMethod:
            deleteEvent(call, result)
        case deleteEventOccurrenceMethod:
            deleteEventOccurrence(call, result)
        case moveEventOccurrenceMethod:
            moveEventOccurrence(call, result)
        case createCalendarMethod:
            createCalendar(call, result)
        case deleteCalendarMethod:
            deleteCalendar(call, result)
        case showEventModalMethod:
            #if os(iOS)
            self.flutterResult = result
            showEventModal(call, result)
            #else
            // Answered with an error rather than FlutterMethodNotImplemented so
            // the Dart side gets a Result carrying the reason, not a
            // MissingPluginException.
            result(FlutterError(
                code: notSupportedErrorCode,
                message: eventModalNotSupportedOnMacMessage,
                details: nil))
            #endif
        case updateCalendarColor:
            updateCalendarColor(call, result)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func hasPermissions(_ result: FlutterResult) {
        let hasPermissions = hasEventPermissions()
        result(hasPermissions)
    }

    /// Every account that might accept a new calendar, most likely first.
    ///
    /// Deliberately returns candidates rather than one guess. Which account
    /// will take a calendar cannot be known in advance -- `saveCalendar` is
    /// the only authority, and it throws "That account does not allow
    /// calendars to be added or removed" for the ones that refuse. Picking a
    /// single source up front means one refusal ends the attempt even when
    /// another account on the same device would have said yes, which is the
    /// bug this replaces.
    private func candidateSources() -> [EKSource] {
        // `eventStore` is built when the plugin registers, which is before the
        // user has granted access, and such a store can hold an empty source
        // list. Refreshing is what makes the accounts visible.
        eventStore.refreshSourcesIfNecessary()

        var ordered: [EKSource] = []
        func add(_ source: EKSource?) {
            guard let source = source else { return }
            guard !ordered.contains(where: { $0.sourceIdentifier == source.sourceIdentifier })
            else { return }
            ordered.append(source)
        }

        // A local store always allows it -- when the device still has one.
        // Turning on iCloud calendars removes it, which is why this cannot be
        // the only candidate.
        add(eventStore.sources.first(where: { $0.sourceType == .local }))

        // iCloud is identified by *title*. `sourceIdentifier` is a UUID, so
        // matching it against "iCloud" -- the obvious thing to reach for --
        // never fires.
        add(eventStore.sources.first(where: {
            $0.sourceType == .calDAV && $0.title.lowercased() == "icloud"
        }))

        // Any remaining account that demonstrably holds a writable calendar.
        // Subscribed and birthday sources hold none, so this excludes them.
        for source in eventStore.sources
        where source.sourceType == .calDAV || source.sourceType == .exchange {
            if source.calendars(for: .event).contains(where: { $0.allowsContentModifications }) {
                add(source)
            }
        }

        // Last, so that nothing which used to work stops working.
        add(eventStore.defaultCalendarForNewEvents?.source)

        return ordered
    }

    private func createCalendar(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
        // Every other method gates on permission; this one never did. Without
        // it a denied user gets "no account accepted a calendar", which sends
        // them looking in entirely the wrong place.
        checkPermissionsThenExecute(permissionsGrantedAction: {
            let arguments = call.arguments as! Dictionary<String, AnyObject>
            let title = arguments[calendarNameArgument] as! String
            let calendarColor = arguments[calendarColorArgument] as? String

            let sources = candidateSources()
            if sources.isEmpty {
                result(FlutterError(
                    code: self.genericError,
                    message: "This device has no calendar account that can hold a new calendar.",
                    details: nil))
                return
            }

            // Try each in turn. A refusal is per-account and a failed save
            // commits nothing, so the next candidate starts from a clean
            // store. Both the calendar and the store are rebuilt per attempt:
            // an EKCalendar that failed to save cannot be reassigned to
            // another source and saved again.
            var failures: [String] = []
            for source in sources {
                let calendar = EKCalendar(for: .event, eventStore: self.eventStore)
                calendar.title = title
                calendar.cgColor = calendarColor.flatMap { PlatformColor(hex: $0)?.cgColor }
                    ?? PlatformColor.red.cgColor
                calendar.source = source

                do {
                    try self.eventStore.saveCalendar(calendar, commit: true)
                    result(calendar.calendarIdentifier)
                    return
                } catch {
                    failures.append("\(source.title) — \(error.localizedDescription)")
                    self.eventStore.reset()
                }
            }

            // Naming what was tried turns the next bug report into something
            // actionable instead of "it didn't work".
            result(FlutterError(
                code: self.genericError,
                message: "No calendar account would accept a new calendar. Tried "
                    + failures.joined(separator: "; "),
                details: nil))
        }, result: result)
    }

    private func updateCalendarColor(_ call: FlutterMethodCall, _ result: FlutterResult) {
        let arguments = call.arguments as! Dictionary<String, AnyObject>
        let calendarId = arguments[calendarIdArgument] as! String
        let color = arguments[calendarColorArgument] as! Int

        guard let calendar = eventStore.calendar(withIdentifier: calendarId) else {
            print("Calendar not found")
            result(false)
            return
        }

        // Update the calendar color
        calendar.cgColor = platformColorFromRGB(color).cgColor

        // Save the changes
        do {
            try eventStore.saveCalendar(calendar, commit: true)
            result(true)  // Assuming the operation was successful, return true
        } catch {
            result(FlutterError(code: self.genericError, message: error.localizedDescription, details: nil))
        }
    }

    func platformColorFromRGB(_ rgbValue: Int) -> PlatformColor {
        return PlatformColor.fromSRGB(
            red: CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0,
            green: CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0,
            blue: CGFloat(rgbValue & 0x0000FF) / 255.0,
            alpha: CGFloat(1.0)
        )
    }

    /// A calendar's colour as the ARGB int the Dart side expects.
    ///
    /// On macOS `NSColor(cgColor:)` is failable and a colour outside an RGB
    /// space has no components to read, so both platforms fall back to opaque
    /// red (the same default `createCalendar` writes) instead of trapping.
    private func argb(of cgColor: CGColor?) -> Int {
        let fallback = 0xFFFF0000
        guard let cgColor = cgColor else { return fallback }
        #if os(iOS)
        return UIColor(cgColor: cgColor).rgb() ?? fallback
        #else
        return NSColor(cgColor: cgColor)?.rgb() ?? fallback
        #endif
    }

    private func retrieveCalendars(_ result: @escaping FlutterResult) {
        checkPermissionsThenExecute(permissionsGrantedAction: {
            let ekCalendars = self.eventStore.calendars(for: .event)
            let defaultCalendar = self.eventStore.defaultCalendarForNewEvents
            var calendars = [DeviceCalendar]()
            for ekCalendar in ekCalendars {
                let calendar = DeviceCalendar(
                    id: ekCalendar.calendarIdentifier,
                    name: ekCalendar.title,
                    isReadOnly: !ekCalendar.allowsContentModifications,
                    isDefault: defaultCalendar?.calendarIdentifier == ekCalendar.calendarIdentifier,
                    color: argb(of: ekCalendar.cgColor),
                    accountName: ekCalendar.source.title,
                    accountType: getAccountType(ekCalendar.source.sourceType))
                calendars.append(calendar)
            }

            self.encodeJsonAndFinish(codable: calendars, result: result)
        }, result: result)
    }

    private func deleteCalendar(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
        checkPermissionsThenExecute(permissionsGrantedAction: {
            let arguments = call.arguments as! Dictionary<String, AnyObject>
            let calendarId = arguments[calendarIdArgument] as! String

            let ekCalendar = self.eventStore.calendar(withIdentifier: calendarId)
            if ekCalendar == nil {
                self.finishWithCalendarNotFoundError(result: result, calendarId: calendarId)
                return
            }

            if !(ekCalendar!.allowsContentModifications) {
                self.finishWithCalendarReadOnlyError(result: result, calendarId: calendarId)
                return
            }

            do {
                try self.eventStore.removeCalendar(ekCalendar!, commit: true)
                result(true)
            } catch {
                self.eventStore.reset()
                result(FlutterError(code: self.genericError, message: error.localizedDescription, details: nil))
            }
        }, result: result)
    }

    private func getAccountType(_ sourceType: EKSourceType) -> String {
        switch (sourceType) {
        case .local:
            return "Local";
        case .exchange:
            return "Exchange";
        case .calDAV:
            return "CalDAV";
        case .mobileMe:
            return "MobileMe";
        case .subscribed:
            return "Subscribed";
        case .birthdays:
            return "Birthdays";
        default:
            return "Unknown";
        }
    }

    private func retrieveEvents(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
        checkPermissionsThenExecute(permissionsGrantedAction: {
            let arguments = call.arguments as! Dictionary<String, AnyObject>
            let calendarId = arguments[calendarIdArgument] as! String
            let startDateMillisecondsSinceEpoch = arguments[startDateArgument] as? NSNumber
            let endDateDateMillisecondsSinceEpoch = arguments[endDateArgument] as? NSNumber
            let eventIdArgs = arguments[eventIdsArgument] as? [String]
            var events = [Event]()
            let specifiedStartEndDates = startDateMillisecondsSinceEpoch != nil && endDateDateMillisecondsSinceEpoch != nil
            if specifiedStartEndDates {
                let startDate = Date (timeIntervalSince1970: startDateMillisecondsSinceEpoch!.doubleValue / 1000.0)
                let endDate = Date (timeIntervalSince1970: endDateDateMillisecondsSinceEpoch!.doubleValue / 1000.0)
                let ekCalendar = self.eventStore.calendar(withIdentifier: calendarId)
                if ekCalendar != nil {
                        var ekEvents = [EKEvent]()
                        let fourYearsInSeconds = 4 * 365 * 24 * 60 * 60
                        let fourYearsTimeInterval = TimeInterval(fourYearsInSeconds)
                        var currentStartDate = startDate
                        // Adding 4 years to the start date
                        var currentEndDate = startDate.addingTimeInterval(fourYearsTimeInterval)
                        while currentEndDate <= endDate {
                            let predicate = self.eventStore.predicateForEvents(
                                withStart: currentStartDate,
                                end: currentEndDate.addingTimeInterval(-1),
                                calendars: [ekCalendar!])
                            let batch = self.eventStore.events(matching: predicate)
                            ekEvents.append(contentsOf: batch)

                            // Move the start and end dates forward by the [fourYearsTimeInterval]
                            currentStartDate = currentEndDate
                            currentEndDate = currentStartDate.addingTimeInterval(fourYearsTimeInterval)
                        }

                        // If the cycle doesn't end exactly on the end date
                        if currentStartDate <= endDate {
                            let predicate = self.eventStore.predicateForEvents(
                                withStart: currentStartDate,
                                end: endDate,
                                calendars: [ekCalendar!])
                            let batch = self.eventStore.events(matching: predicate)
                            ekEvents.append(contentsOf: batch)
                        }

                    for ekEvent in ekEvents {
                        let event = createEventFromEkEvent(calendarId: calendarId, ekEvent: ekEvent)
                        events.append(event)
                    }
                }
            }

            guard let eventIds = eventIdArgs else {
              self.encodeJsonAndFinish(codable: events, result: result)
              return
            }

            if specifiedStartEndDates {
                events = events.filter({ (e) -> Bool in
                    e.calendarId == calendarId && eventIds.contains(e.eventId)
                })

                self.encodeJsonAndFinish(codable: events, result: result)
                return
            }

            for eventId in eventIds {
                // The id-only branch: no date range was given, so there is no
                // predicate scan above to fall back on and this lookup is the
                // whole answer. It was the raw event(withIdentifier:), which
                // resolveEvent's doc comment describes as always returning nil
                // for the identifiers this plugin hands out -- so an eventIds
                // query returned an empty list for events that plainly exist,
                // and a caller reading one event back by id got nothing.
                let ekEvent = self.resolveEvent(eventId: eventId, calendarId: calendarId)
                if ekEvent == nil {
                    continue
                }

                let event = createEventFromEkEvent(calendarId: calendarId, ekEvent: ekEvent!)

                events.append(event)
            }

            self.encodeJsonAndFinish(codable: events, result: result)
        }, result: result)
    }

    private func createEventFromEkEvent(calendarId: String, ekEvent: EKEvent) -> Event {
        var attendees = [Attendee]()
        if ekEvent.attendees != nil {
            for ekParticipant in ekEvent.attendees! {
                let attendee = convertEkParticipantToAttendee(ekParticipant: ekParticipant)
                if attendee == nil {
                    continue
                }

                attendees.append(attendee!)
            }
        }

        var reminders = [Reminder]()
        if ekEvent.alarms != nil {
            for alarm in ekEvent.alarms! {
                reminders.append(Reminder(minutes: Int(-alarm.relativeOffset / 60)))
            }
        }

        let recurrenceRule = parseEKRecurrenceRules(ekEvent)
        let event = Event(
            eventId: ekEvent.calendarItemExternalIdentifier,
            calendarId: calendarId,
            eventTitle: ekEvent.title ?? "New Event",
            eventDescription: ekEvent.notes,
            eventStartDate: Int64(ekEvent.startDate.millisecondsSinceEpoch),
            eventEndDate: Int64(ekEvent.endDate.millisecondsSinceEpoch),
            eventStartTimeZone: ekEvent.timeZone?.identifier,
            eventAllDay: ekEvent.isAllDay,
            attendees: attendees,
            eventLocation: ekEvent.location,
            eventURL: ekEvent.url?.absoluteString,
            recurrenceRule: recurrenceRule,
            organizer: convertEkParticipantToAttendee(ekParticipant: ekEvent.organizer),
            reminders: reminders,
            availability: convertEkEventAvailability(ekEventAvailability: ekEvent.availability),
            eventStatus: convertEkEventStatus(ekEventStatus: ekEvent.status),
            iCalUID: ekEvent.calendarItemExternalIdentifier
        )

        return event
    }

    private func convertEkParticipantToAttendee(ekParticipant: EKParticipant?) -> Attendee? {
        if ekParticipant == nil || ekParticipant?.emailAddress == nil {
            return nil
        }

        let attendee = Attendee(
            name: ekParticipant!.name,
            emailAddress:  ekParticipant!.emailAddress!,
            role: ekParticipant!.participantRole.rawValue,
            attendanceStatus: ekParticipant!.participantStatus.rawValue,
            isCurrentUser: ekParticipant!.isCurrentUser
        )

        return attendee
    }

    private func convertEkEventAvailability(ekEventAvailability: EKEventAvailability?) -> Availability? {
        switch ekEventAvailability {
        case .busy:
            return Availability.BUSY
        case .free:
            return Availability.FREE
        case .tentative:
            return Availability.TENTATIVE
        case .unavailable:
            return Availability.UNAVAILABLE
        default:
            return nil
        }
    }

    private func convertEkEventStatus(ekEventStatus: EKEventStatus?) -> EventStatus? {
        switch ekEventStatus {
        case .confirmed:
            return EventStatus.CONFIRMED
        case .tentative:
            return EventStatus.TENTATIVE
        case .canceled:
            return EventStatus.CANCELED
        case .none?:
            return EventStatus.NONE
        default:
            return nil
        }
    }
    
    private func parseEKRecurrenceRules(_ ekEvent: EKEvent) -> RecurrenceRule? {
        var recurrenceRule: RecurrenceRule?
        if ekEvent.hasRecurrenceRules {
            let ekRecurrenceRule = ekEvent.recurrenceRules![0]
            var frequency: String
            switch ekRecurrenceRule.frequency {
            case EKRecurrenceFrequency.daily:
                frequency = "DAILY"
            case EKRecurrenceFrequency.weekly:
                frequency = "WEEKLY"
            case EKRecurrenceFrequency.monthly:
                frequency = "MONTHLY"
            case EKRecurrenceFrequency.yearly:
                frequency = "YEARLY"
            default:
                frequency = "DAILY"
            }

            var count: Int?
            var endDate: String?
            if(ekRecurrenceRule.recurrenceEnd?.occurrenceCount != nil  && ekRecurrenceRule.recurrenceEnd?.occurrenceCount != 0) {
                count = ekRecurrenceRule.recurrenceEnd?.occurrenceCount
            }

            let endDateRaw = ekRecurrenceRule.recurrenceEnd?.endDate
            if(endDateRaw != nil) {
                endDate = formatUntilUtc(dateTime: endDateRaw!)
            }

            let byWeekDays = ekRecurrenceRule.daysOfTheWeek
            let byMonthDays = ekRecurrenceRule.daysOfTheMonth
            let byYearDays = ekRecurrenceRule.daysOfTheYear
            let byWeeks = ekRecurrenceRule.weeksOfTheYear
            let byMonths = ekRecurrenceRule.monthsOfTheYear
            let bySetPositions = ekRecurrenceRule.setPositions

            recurrenceRule = RecurrenceRule(
                freq: frequency,
                count: count,
                interval: ekRecurrenceRule.interval,
                until: endDate,
                byday: byWeekDays?.map {weekDayToString($0)},
                bymonthday: byMonthDays?.map {Int(truncating: $0)},
                byyearday: byYearDays?.map {Int(truncating: $0)},
                byweekno: byWeeks?.map {Int(truncating: $0)},
                bymonth: byMonths?.map {Int(truncating: $0)},
                bysetpos: bySetPositions?.map {Int(truncating: $0)},
                sourceRruleString: rruleStringFromEKRRule(ekRecurrenceRule)
            )
        }
        //print("RECURRENCERULE_RESULT: \(recurrenceRule as AnyObject)")
        return recurrenceRule
    }

    private func weekDayToString(_ entry : EKRecurrenceDayOfWeek) -> String {
        let weekNumber = entry.weekNumber
        let day = dayValueToString(entry.dayOfTheWeek.rawValue)
        if (weekNumber == 0) {
            return "\(day)"
        } else {
            return "\(weekNumber)\(day)"
        }
    }

    private func dayValueToString(_ day: Int) -> String {
        switch day {
        case 1: return "SU"
        case 2: return "MO"
        case 3: return "TU"
        case 4: return "WE"
        case 5: return "TH"
        case 6: return "FR"
        case 7: return "SA"
        default: return "SU"
        }
    }

    /// Renders a recurrence end (RRULE `UNTIL`) as a UTC instant with a `Z`
    /// suffix, per RFC 5545 §3.3.10: UNTIL must be UTC when DTSTART carries a
    /// time zone, and `EKRecurrenceEnd.endDate` is an absolute `Date` anyway.
    ///
    /// This used to render in `TimeZone.current` with no suffix, a floating
    /// local time. The same series then read back with a different UNTIL in
    /// every zone the phone visited, so anything keyed on the rule string
    /// (TaskIt's legacy recurring-occurrence IDs) changed whenever the phone
    /// travelled. A UTC rendering reads the same everywhere.
    ///
    /// Formatted from Gregorian components with a fixed locale, so neither the
    /// user's calendar system nor their 12/24-hour setting can leak in.
    private func formatUntilUtc(dateTime: Date) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_US_POSIX")
        calendar.timeZone = TimeZone(identifier: "UTC")!

        func twoDigits(_ n: Int) -> String {
            if (n < 10) {return "0\(n)"} else {return "\(n)"}
        }

        func fourDigits(_ n: Int) -> String {
            let absolute = abs(n)
            let sign = n < 0 ? "-" : ""
            if (absolute >= 1000) {return "\(n)"}
            if (absolute >= 100) {return "\(sign)0\(absolute)"}
            if (absolute >= 10) {return "\(sign)00\(absolute)"}
            return "\(sign)000\(absolute)"
        }

        let components = calendar.dateComponents(
            [.year, .month, .day, .hour, .minute, .second], from: dateTime)
        let year = components.year ?? 0

        assert(year >= 0 && year <= 9999)

        let yearString = fourDigits(year)
        let monthString = twoDigits(components.month ?? 1)
        let dayString = twoDigits(components.day ?? 1)
        let hourString = twoDigits(components.hour ?? 0)
        let minuteString = twoDigits(components.minute ?? 0)
        let secondString = twoDigits(components.second ?? 0)
        return "\(yearString)-\(monthString)-\(dayString)T\(hourString):\(minuteString):\(secondString)Z"
    }

    /// Parses an `until` argument from Dart into the instant it names.
    ///
    /// Accepts both `yyyy-MM-ddTHH:mm:ssZ` and the same without the `Z`, and
    /// reads either as UTC. The Dart side's `rrule` JSON encoder never writes
    /// the suffix, but its `until` is always a UTC `DateTime`, and since
    /// [formatUntilUtc] that value is the true UTC instant, so the round trip
    /// is exact. A suffix-less value from an older build was always read as
    /// UTC here too, so nothing that parsed before parses differently now.
    private func parseUntilUtc(_ value: String) -> Date? {
        var trimmed = value
        if trimmed.hasSuffix("Z") || trimmed.hasSuffix("z") {
            trimmed.removeLast()
        }
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.timeZone = TimeZone(identifier: "UTC")
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        return dateFormatter.date(from: trimmed)
    }

    private func createEKRecurrenceRules(_ arguments: [String : AnyObject]) -> [EKRecurrenceRule]?{
        let recurrenceRuleArguments = arguments[recurrenceRuleArgument] as? Dictionary<String, AnyObject>

        //print("ARGUMENTS: \(recurrenceRuleArguments as AnyObject)")

        if recurrenceRuleArguments == nil {
            return nil
        }

        let recurrenceFrequency = recurrenceRuleArguments![recurrenceFrequencyArgument] as? String
        let totalOccurrences = recurrenceRuleArguments![countArgument] as? NSInteger
        let interval = recurrenceRuleArguments![intervalArgument] as? NSInteger
        var recurrenceInterval = 1
        let endDate = recurrenceRuleArguments![untilArgument] as? String
        var namedFrequency: EKRecurrenceFrequency
        switch recurrenceFrequency {
        case "YEARLY":
            namedFrequency = EKRecurrenceFrequency.yearly
        case "MONTHLY":
            namedFrequency = EKRecurrenceFrequency.monthly
        case "WEEKLY":
            namedFrequency = EKRecurrenceFrequency.weekly
        case "DAILY":
            namedFrequency = EKRecurrenceFrequency.daily
        default:
            namedFrequency = EKRecurrenceFrequency.daily
        }

        var recurrenceEnd: EKRecurrenceEnd?
        if endDate != nil {
            let dateTime = parseUntilUtc(endDate!)
            if dateTime != nil {
                recurrenceEnd = EKRecurrenceEnd(end: dateTime!)
            }
        } else if(totalOccurrences != nil && totalOccurrences! > 0) {
            recurrenceEnd = EKRecurrenceEnd(occurrenceCount: totalOccurrences!)
        }

        if interval != nil && interval! > 1 {
            recurrenceInterval = interval!
        }

        let byWeekDaysStrings = recurrenceRuleArguments![byWeekDaysArgument] as? [String]
        var byWeekDays = [EKRecurrenceDayOfWeek]()

        if (byWeekDaysStrings != nil) {
            byWeekDaysStrings?.forEach { string in
                let entry = recurrenceDayOfWeekFromString(recDay: string)
                if entry != nil {byWeekDays.append(entry!)}
            }
        }

        let byMonthDays = recurrenceRuleArguments![byMonthDaysArgument] as? [Int]
        let byYearDays = recurrenceRuleArguments![byYearDaysArgument] as? [Int]
        let byWeeks = recurrenceRuleArguments![byWeeksArgument] as? [Int]
        let byMonths = recurrenceRuleArguments![byMonthsArgument] as? [Int]
        let bySetPositions = recurrenceRuleArguments![bySetPositionsArgument] as? [Int]

        let ekrecurrenceRule = EKRecurrenceRule(
            recurrenceWith: namedFrequency,
            interval: recurrenceInterval,
            daysOfTheWeek: byWeekDays.isEmpty ? nil : byWeekDays,
            daysOfTheMonth: byMonthDays?.map {NSNumber(value: $0)},
            monthsOfTheYear: byMonths?.map {NSNumber(value: $0)},
            weeksOfTheYear: byWeeks?.map {NSNumber(value: $0)},
            daysOfTheYear: byYearDays?.map {NSNumber(value: $0)},
            setPositions: bySetPositions?.map {NSNumber(value: $0)},
            end: recurrenceEnd)
        //print("ekrecurrenceRule: \(String(describing: ekrecurrenceRule))")
        return [ekrecurrenceRule]
    }

    private func rruleStringFromEKRRule(_ ekRrule: EKRecurrenceRule) -> String {
        let ekRRuleAnyObject = ekRrule as AnyObject
        var ekRRuleString = "\(ekRRuleAnyObject)"
        if let range = ekRRuleString.range(of: "RRULE ") {
            ekRRuleString = String(ekRRuleString[range.upperBound...])
            //print("EKRULE_RESULT_STRING: \(ekRRuleString)")
        }
        return ekRRuleString
    }

    private func setAttendees(_ arguments: [String : AnyObject], _ ekEvent: EKEvent?) {
        let attendeesArguments = arguments[attendeesArgument] as? [Dictionary<String, AnyObject>]
        if attendeesArguments == nil {
            return
        }

        var attendees = [EKParticipant]()
        for attendeeArguments in attendeesArguments! {
            let name = attendeeArguments[nameArgument] as! String
            let emailAddress = attendeeArguments[emailAddressArgument] as! String
            let role = attendeeArguments[roleArgument] as! Int

            if (ekEvent!.attendees != nil) {
                let existingAttendee = ekEvent!.attendees!.first { element in
                    return element.emailAddress == emailAddress
                }
                if existingAttendee != nil && ekEvent!.organizer?.emailAddress != existingAttendee?.emailAddress{
                    attendees.append(existingAttendee!)
                    continue
                }
            }

            let attendee = createParticipant(
                name: name,
                emailAddress: emailAddress,
                role: role)

            if (attendee == nil) {
                continue
            }

            attendees.append(attendee!)
        }

        ekEvent!.setValue(attendees, forKey: "attendees")
    }

    private func createReminders(_ arguments: [String : AnyObject]) -> [EKAlarm]?{
        let remindersArguments = arguments[remindersArgument] as? [Dictionary<String, AnyObject>]
        if remindersArguments == nil {
            return nil
        }

        var reminders = [EKAlarm]()
        for reminderArguments in remindersArguments! {
            let minutes = reminderArguments[minutesArgument] as! Int
            reminders.append(EKAlarm.init(relativeOffset: 60 * Double(-minutes)))
        }

        return reminders
    }

    private func recurrenceDayOfWeekFromString(recDay: String) -> EKRecurrenceDayOfWeek? {
        let results = recDay.match("(?:(\\+|-)?([0-9]{1,2}))?([A-Za-z]{2})").first
        var recurrenceDayOfWeek : EKRecurrenceDayOfWeek?
        if (results != nil) {
            var occurrence : Int?
            let numberMatch = results![2]
            if (!numberMatch.isEmpty) {
                occurrence = Int(numberMatch)
                if (1 > occurrence! || occurrence! > 53) {
                    print("OCCURRENCE_ERROR: OUT OF RANGE -> \(String(describing: occurrence))")
                }
                if (results![1] == "-") {
                    occurrence = -occurrence!
                }
            }
            let dayMatch = results![3]

            var weekday = EKWeekday.monday

            switch dayMatch {
            case "MO":
                weekday = EKWeekday.monday
            case "TU":
                weekday = EKWeekday.tuesday
            case "WE":
                weekday = EKWeekday.wednesday
            case "TH":
                weekday = EKWeekday.thursday
            case "FR":
                weekday = EKWeekday.friday
            case "SA":
                weekday = EKWeekday.saturday
            case "SU":
                weekday = EKWeekday.sunday
            default:
                weekday = EKWeekday.sunday
            }

            if occurrence != nil {
                recurrenceDayOfWeek = EKRecurrenceDayOfWeek(dayOfTheWeek: weekday, weekNumber: occurrence!)
            } else {
                recurrenceDayOfWeek = EKRecurrenceDayOfWeek(weekday)
            }
        }
        return recurrenceDayOfWeek
    }


    private func setAvailability(_ arguments: [String : AnyObject]) -> EKEventAvailability? {
        guard let availabilityValue = arguments[availabilityArgument] as? String else {
            return .unavailable
        }

        switch availabilityValue.uppercased() {
        case Availability.BUSY.rawValue:
            return .busy
        case Availability.FREE.rawValue:
            return .free
        case Availability.TENTATIVE.rawValue:
            return .tentative
        case Availability.UNAVAILABLE.rawValue:
            return .unavailable
        default:
            return nil
        }
    }

    /// Resolves an event from the identifier this plugin hands out.
    ///
    /// `createOrUpdateEvent` and `retrieveEvents` both return
    /// `calendarItemExternalIdentifier`, so that is what every caller stores and
    /// passes back. `event(withIdentifier:)` takes an `EKEvent.eventIdentifier`
    /// instead -- a different string -- so resolving with it always returns nil
    /// and the operation reports "event not found" while doing nothing.
    ///
    /// An external identifier is not unique across calendars (copying an event
    /// to another calendar carries it over), so prefer the match in the calendar
    /// the caller named. `event(withIdentifier:)` stays as a fallback for any
    /// caller holding the other kind of identifier.
    ///
    /// Shared rather than repeated: this bug has now been fixed twice, once per
    /// copy of the same three lines.
    ///
    /// **`calendarItems(withExternalIdentifier:)` is not enough on its own.** On
    /// a device writing to a *local* calendar it returns nothing for an event
    /// `retrieveEvents` had returned moments earlier in the same pass — external
    /// identifiers are a CalDAV/server concept, and locally-created events are
    /// not reliably indexed by them. So the last resort is what `deleteEvent`'s
    /// date-range branch has always done, and the reason that branch worked
    /// while this one did not: scan a predicate and match in memory.
    private func resolveEvent(eventId: String, calendarId: String?) -> EKEvent? {
        let externalMatches = self.eventStore
            .calendarItems(withExternalIdentifier: eventId)
            .compactMap { $0 as? EKEvent }

        if let match = externalMatches.first(where: { $0.calendar?.calendarIdentifier == calendarId })
            ?? externalMatches.first {
            return match
        }

        // For a caller that stored the other kind of identifier.
        if let byIdentifier = self.eventStore.event(withIdentifier: eventId) {
            return byIdentifier
        }

        return self.scanForEvent(eventId: eventId, calendarId: calendarId)
    }

    /// Finds an event by scanning, for the calendars the identifier lookups
    /// cannot see into.
    ///
    /// A predicate needs a bounded range, so this cannot be exhaustive. The
    /// window is deliberately wider than any caller's own — an event is most
    /// worth finding precisely when it has drifted out of the range its caller
    /// was looking at — and stays under the four years beyond which EventKit
    /// stops honouring the range.
    private func scanForEvent(eventId: String, calendarId: String?) -> EKEvent? {
        let calendars = calendarId
            .flatMap { self.eventStore.calendar(withIdentifier: $0) }
            .map { [$0] }

        let start = Date(timeIntervalSinceNow: -400 * 24 * 60 * 60)
        let end = Date(timeIntervalSinceNow: 800 * 24 * 60 * 60)
        let predicate = self.eventStore.predicateForEvents(withStart: start, end: end, calendars: calendars)

        return self.eventStore.events(matching: predicate).first(where: {
            $0.calendarItemExternalIdentifier == eventId || $0.eventIdentifier == eventId
        })
    }

    private func createOrUpdateEvent(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
        checkPermissionsThenExecute(permissionsGrantedAction: {
            let arguments = call.arguments as! Dictionary<String, AnyObject>
            let calendarId = arguments[calendarIdArgument] as! String
            let eventId = arguments[eventIdArgument] as? String
            let isAllDay = (arguments[eventAllDayArgument] as? Bool) ?? false
            let startDateMillisecondsSinceEpoch = arguments[eventStartDateArgument] as! NSNumber
            let endDateDateMillisecondsSinceEpoch = arguments[eventEndDateArgument] as! NSNumber
            let startDate = Date (timeIntervalSince1970: startDateMillisecondsSinceEpoch.doubleValue / 1000.0)
            let endDate = Date (timeIntervalSince1970: endDateDateMillisecondsSinceEpoch.doubleValue / 1000.0)
            let startTimeZoneString = arguments[eventStartTimeZoneArgument] as? String
            let title = arguments[self.eventTitleArgument] as? String
            let description = arguments[self.eventDescriptionArgument] as? String
            let location = arguments[self.eventLocationArgument] as? String
            let url = arguments[self.eventURLArgument] as? String
            let ekCalendar = self.eventStore.calendar(withIdentifier: calendarId)
            if (ekCalendar == nil) {
                self.finishWithCalendarNotFoundError(result: result, calendarId: calendarId)
                return
            }

            if !(ekCalendar!.allowsContentModifications) {
                self.finishWithCalendarReadOnlyError(result: result, calendarId: calendarId)
                return
            }

            var ekEvent: EKEvent?
            if eventId == nil {
                ekEvent = EKEvent.init(eventStore: self.eventStore)
            } else {
                ekEvent = self.resolveEvent(eventId: eventId!, calendarId: calendarId)
                if(ekEvent == nil) {
                    self.finishWithEventNotFoundError(result: result, eventId: eventId!)
                    return
                }
            }

            ekEvent!.title = title ?? ""
            ekEvent!.notes = description
            ekEvent!.isAllDay = isAllDay
            ekEvent!.startDate = startDate
            ekEvent!.endDate = endDate

            if (!isAllDay) {
                let timeZone = TimeZone(identifier: startTimeZoneString ?? TimeZone.current.identifier) ?? .current
                ekEvent!.timeZone = timeZone
            }

            ekEvent!.calendar = ekCalendar!
            ekEvent!.location = location

            // Create and add URL object only when if the input string is not empty or nil
            if let urlCheck = url, !urlCheck.isEmpty {
                let iosUrl = URL(string: url ?? "")
                ekEvent!.url = iosUrl
            }
            else {
                ekEvent!.url = nil
            }

            ekEvent!.recurrenceRules = createEKRecurrenceRules(arguments)
            setAttendees(arguments, ekEvent)
            ekEvent!.alarms = createReminders(arguments)

            if let availability = setAvailability(arguments) {
                ekEvent!.availability = availability
            }

            do {
                try self.eventStore.save(ekEvent!, span: .futureEvents)
                result(ekEvent!.calendarItemExternalIdentifier)
            } catch {
                self.eventStore.reset()
                result(FlutterError(code: self.genericError, message: error.localizedDescription, details: nil))
            }
        }, result: result)
    }

    private func createParticipant(name: String, emailAddress: String, role: Int) -> EKParticipant? {
        let ekAttendeeClass: AnyClass? = NSClassFromString("EKAttendee")
        if let type = ekAttendeeClass as? NSObject.Type {
            let participant = type.init()
            participant.setValue(UUID().uuidString, forKey: "UUID")
            participant.setValue(name, forKey: "displayName")
            participant.setValue(emailAddress, forKey: "emailAddress")
            participant.setValue(role, forKey: "participantRole")
            return participant as? EKParticipant
        }
        return nil
    }

    private func deleteEvent(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
        checkPermissionsThenExecute(permissionsGrantedAction: {
            let arguments = call.arguments as! Dictionary<String, AnyObject>
            let calendarId = arguments[calendarIdArgument] as! String
            let eventId = arguments[eventIdArgument] as! String
            let startDateNumber = arguments[eventStartDateArgument] as? NSNumber
            let endDateNumber = arguments[eventEndDateArgument] as? NSNumber
            let followingInstances = arguments[followingInstancesArgument] as? Bool

            let ekCalendar = self.eventStore.calendar(withIdentifier: calendarId)
            if ekCalendar == nil {
                self.finishWithCalendarNotFoundError(result: result, calendarId: calendarId)
                return
            }

            if !(ekCalendar!.allowsContentModifications) {
                self.finishWithCalendarReadOnlyError(result: result, calendarId: calendarId)
                return
            }

            if (startDateNumber == nil && endDateNumber == nil && followingInstances == nil) {
                // Resolve by the SAME identifier the plugin hands out; see
                // resolveEvent. The date-range branch below matches on it too.
                let ekEvent = self.resolveEvent(eventId: eventId, calendarId: calendarId)

                if ekEvent == nil {
                    self.finishWithEventNotFoundError(result: result, eventId: eventId)
                    return
                }

                do {
                    try self.eventStore.remove(ekEvent!, span: .futureEvents)
                    result(true)
                } catch {
                    self.eventStore.reset()
                    result(FlutterError(code: self.genericError, message: error.localizedDescription, details: nil))
                }
            }
            else {
                let startDate = Date (timeIntervalSince1970: startDateNumber!.doubleValue / 1000.0)
                let endDate = Date (timeIntervalSince1970: endDateNumber!.doubleValue / 1000.0)

                let predicate = self.eventStore.predicateForEvents(withStart: startDate, end: endDate, calendars: nil)
                let foundEkEvents = self.eventStore.events(matching: predicate) as [EKEvent]?

                if foundEkEvents == nil || foundEkEvents?.count == 0 {
                    self.finishWithEventNotFoundError(result: result, eventId: eventId)
                    return
                }

                let ekEvent = foundEkEvents!.first(where: {$0.calendarItemExternalIdentifier == eventId})

                do {
                    if (!followingInstances!) {
                        try self.eventStore.remove(ekEvent!, span: .thisEvent, commit: true)
                    }
                    else {
                        try self.eventStore.remove(ekEvent!, span: .futureEvents, commit: true)
                    }

                    result(true)
                } catch {
                    self.eventStore.reset()
                    result(FlutterError(code: self.genericError, message: error.localizedDescription, details: nil))
                }
            }
        }, result: result)
    }

    /// Deletes one occurrence of one event, or nothing.
    ///
    /// For calendars the app does not own. `deleteEvent` is not safe there: its
    /// date-range branch searches every calendar and takes the first ID match,
    /// and its other branch removes future events and, through `resolveEvent`,
    /// can fall back to a match in another calendar. Here the calendar, the ID
    /// and the start must all match, and anything unclear is refused.
    private func deleteEventOccurrence(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
        checkPermissionsThenExecute(permissionsGrantedAction: {
            guard let arguments = call.arguments as? [String: Any],
                  let calendarId = arguments[calendarIdArgument] as? String,
                  let eventId = arguments[eventIdArgument] as? String, !eventId.isEmpty,
                  let occurrenceStartNumber = arguments[occurrenceStartArgument] as? NSNumber
            else {
                result(FlutterError(code: self.invalidArgumentErrorCode, message: self.deleteOccurrenceInvalidArgumentsMessage, details: nil))
                return
            }

            guard let ekCalendar = self.eventStore.calendar(withIdentifier: calendarId) else {
                self.finishWithCalendarNotFoundError(result: result, calendarId: calendarId)
                return
            }

            guard ekCalendar.allowsContentModifications else {
                self.finishWithCalendarReadOnlyError(result: result, calendarId: calendarId)
                return
            }

            let matches = self.occurrencesMatching(
                calendar: ekCalendar, eventId: eventId, occurrenceStartMillis: occurrenceStartNumber)

            guard let ekEvent = matches.first else {
                self.finishWithEventNotFoundError(result: result, eventId: eventId)
                return
            }

            guard matches.count == 1 else {
                let message = String(format: self.ambiguousEventErrorMessageFormat, eventId)
                result(FlutterError(code: self.ambiguousEventErrorCode, message: message, details: nil))
                return
            }

            // Removing one of these can send a cancellation or a decline.
            if ekEvent.organizer != nil || ekEvent.hasAttendees || !(ekEvent.attendees ?? []).isEmpty {
                let message = String(format: self.eventHasParticipantsErrorMessageFormat, eventId)
                result(FlutterError(code: self.eventHasParticipantsErrorCode, message: message, details: nil))
                return
            }

            do {
                try self.eventStore.remove(ekEvent, span: .thisEvent, commit: true)
                result(true)
            } catch {
                self.eventStore.reset()
                result(FlutterError(code: self.genericError, message: error.localizedDescription, details: nil))
            }
        }, result: result)
    }

    /// The occurrences in `calendar` whose ID is `eventId` and whose start is
    /// `occurrenceStartMillis`. Shared by the strict delete and the strict move.
    private func occurrencesMatching(calendar ekCalendar: EKCalendar, eventId: String, occurrenceStartMillis: NSNumber) -> [EKEvent] {
        // `createEventFromEkEvent` returns `startDate` as plain epoch
        // milliseconds for every event, all-day ones included (local
        // midnight), so the same comparison holds for all of them. The
        // second of tolerance covers its truncation to whole milliseconds.
        let calendarId = ekCalendar.calendarIdentifier
        let occurrenceStart = occurrenceStartMillis.doubleValue / 1000.0
        let day: TimeInterval = 24 * 60 * 60
        let predicate = eventStore.predicateForEvents(
            withStart: Date(timeIntervalSince1970: occurrenceStart - day),
            end: Date(timeIntervalSince1970: occurrenceStart + day),
            calendars: [ekCalendar])

        return eventStore.events(matching: predicate).filter { candidate in
            guard candidate.calendar?.calendarIdentifier == calendarId,
                  candidate.calendarItemExternalIdentifier == eventId || candidate.eventIdentifier == eventId,
                  let start = candidate.startDate
            else { return false }
            return abs(start.timeIntervalSince1970 - occurrenceStart) < 1
        }
    }

    /// Moves one single event to a new start and end, or changes nothing.
    ///
    /// For calendars the app does not own. `createOrUpdateEvent` is not safe
    /// there: it rewrites the title, notes, alarms, attendees and recurrence
    /// from the Dart event, resolves the ID with fallbacks, and saves with
    /// `.futureEvents`. Here the calendar, the ID and the current start must all
    /// match, only `startDate` and `endDate` are set, and repeating events are
    /// refused: moving one occurrence changes the occurrence's identity.
    private func moveEventOccurrence(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
        checkPermissionsThenExecute(permissionsGrantedAction: {
            guard let arguments = call.arguments as? [String: Any],
                  let calendarId = arguments[calendarIdArgument] as? String,
                  let eventId = arguments[eventIdArgument] as? String, !eventId.isEmpty,
                  let occurrenceStartNumber = arguments[occurrenceStartArgument] as? NSNumber,
                  let newStartNumber = arguments[newStartArgument] as? NSNumber,
                  let newEndNumber = arguments[newEndArgument] as? NSNumber,
                  newEndNumber.int64Value >= newStartNumber.int64Value
            else {
                result(FlutterError(code: self.invalidArgumentErrorCode, message: self.moveOccurrenceInvalidArgumentsMessage, details: nil))
                return
            }

            guard let ekCalendar = self.eventStore.calendar(withIdentifier: calendarId) else {
                self.finishWithCalendarNotFoundError(result: result, calendarId: calendarId)
                return
            }

            guard ekCalendar.allowsContentModifications else {
                self.finishWithCalendarReadOnlyError(result: result, calendarId: calendarId)
                return
            }

            let matches = self.occurrencesMatching(
                calendar: ekCalendar, eventId: eventId, occurrenceStartMillis: occurrenceStartNumber)

            guard let ekEvent = matches.first else {
                self.finishWithEventNotFoundError(result: result, eventId: eventId)
                return
            }

            guard matches.count == 1 else {
                let message = String(format: self.moveAmbiguousEventErrorMessageFormat, eventId)
                result(FlutterError(code: self.ambiguousEventErrorCode, message: message, details: nil))
                return
            }

            // A moved occurrence gets a new identity, and a detached one is
            // tied to its series; neither is a single event to move.
            if ekEvent.hasRecurrenceRules || !(ekEvent.recurrenceRules ?? []).isEmpty || ekEvent.isDetached {
                let message = String(format: self.moveEventRepeatsErrorMessageFormat, eventId)
                result(FlutterError(code: self.eventRepeatsErrorCode, message: message, details: nil))
                return
            }

            // Moving one of these can send an update to the attendees.
            if ekEvent.organizer != nil || ekEvent.hasAttendees || !(ekEvent.attendees ?? []).isEmpty {
                let message = String(format: self.moveEventHasParticipantsErrorMessageFormat, eventId)
                result(FlutterError(code: self.eventHasParticipantsErrorCode, message: message, details: nil))
                return
            }

            // Only the dates: the all-day flag, time zone, title, notes,
            // location, URL, alarms, availability and the rest stay as they are.
            ekEvent.startDate = Date(timeIntervalSince1970: newStartNumber.doubleValue / 1000.0)
            ekEvent.endDate = Date(timeIntervalSince1970: newEndNumber.doubleValue / 1000.0)

            do {
                try self.eventStore.save(ekEvent, span: .thisEvent, commit: true)
                result(true)
            } catch {
                self.eventStore.reset()
                result(FlutterError(code: self.genericError, message: error.localizedDescription, details: nil))
            }
        }, result: result)
    }

    private func finishWithUnauthorizedError(result: @escaping FlutterResult) {
        result(FlutterError(code:self.unauthorizedErrorCode, message: self.unauthorizedErrorMessage, details: nil))
    }

    private func finishWithCalendarNotFoundError(result: @escaping FlutterResult, calendarId: String) {
        let errorMessage = String(format: self.calendarNotFoundErrorMessageFormat, calendarId)
        result(FlutterError(code:self.notFoundErrorCode, message: errorMessage, details: nil))
    }

    private func finishWithCalendarReadOnlyError(result: @escaping FlutterResult, calendarId: String) {
        let errorMessage = String(format: self.calendarReadOnlyErrorMessageFormat, calendarId)
        result(FlutterError(code:self.notAllowed, message: errorMessage, details: nil))
    }

    private func finishWithEventNotFoundError(result: @escaping FlutterResult, eventId: String) {
        let errorMessage = String(format: self.eventNotFoundErrorMessageFormat, eventId)
        result(FlutterError(code:self.notFoundErrorCode, message: errorMessage, details: nil))
    }

    private func encodeJsonAndFinish<T: Codable>(codable: T, result: @escaping FlutterResult) {
        do {
            let jsonEncoder = JSONEncoder()
            let jsonData = try jsonEncoder.encode(codable)
            let jsonString = String(data: jsonData, encoding: .utf8)
            result(jsonString)
        } catch {
            result(FlutterError(code: genericError, message: error.localizedDescription, details: nil))
        }
    }

    private func checkPermissionsThenExecute(permissionsGrantedAction: () -> Void, result: @escaping FlutterResult) {
        if hasEventPermissions() {
            permissionsGrantedAction()
            return
        }
        self.finishWithUnauthorizedError(result: result)
    }

    private func requestPermissions(_ completion: @escaping (Bool) -> Void) {
        if hasEventPermissions() {
            completion(true)
            return
        }
        // EventKit calls back on an arbitrary queue; the channel reply belongs
        // on the main thread (the macOS embedder is the stricter of the two).
        let finish: (Bool) -> Void = { accessGranted in
            DispatchQueue.main.async { completion(accessGranted) }
        }
        if #available(iOS 17, macOS 14, *) {
            eventStore.requestFullAccessToEvents {
                (accessGranted: Bool, _: Error?) in
                finish(accessGranted)
            }
        } else {
            eventStore.requestAccess(to: .event, completion: {
                (accessGranted: Bool, _: Error?) in
                finish(accessGranted)
            })
        }
    }

    private func hasEventPermissions() -> Bool {
        let status = EKEventStore.authorizationStatus(for: .event)
        if #available(iOS 17, macOS 14, *) {
            return status == EKAuthorizationStatus.fullAccess
        } else {
            return status == EKAuthorizationStatus.authorized
        }
    }
}

/// The class's name before macOS support; kept so existing references compile.
public typealias SwiftDeviceCalendarPlugin = DeviceCalendarPlugin

#if os(iOS)
// The event sheet is EventKitUI, which is iOS (and Catalyst) only. On macOS
// `showiOSEventModal` answers with a 501 FlutterError from `handle`.
extension DeviceCalendarPlugin: EKEventViewDelegate, UINavigationControllerDelegate {
    fileprivate func showEventModal(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
        checkPermissionsThenExecute(permissionsGrantedAction: {
            let arguments = call.arguments as! Dictionary<String, AnyObject>
            let eventId = arguments[eventIdArgument] as! String
            // Was `eventStore.event(withIdentifier:)`, which resolveEvent's
            // own doc comment describes as always returning nil for the
            // identifiers this plugin hands out -- and it did: presenting
            // the sheet for a real pending invitation failed with "The
            // event with the ID %@ could not be found". Same bug as the two
            // resolveEvent was written to end; this path was missed because
            // nothing called it. calendarId is not on the channel for this
            // method, so the scan falls back to every calendar.
            let event = self.resolveEvent(eventId: eventId, calendarId: nil)

            if event != nil {
                let eventController = EKEventViewController()
                eventController.event = event!
                eventController.delegate = self
                eventController.allowsEditing = true
                eventController.allowsCalendarPreview = true

                let flutterViewController = getTopMostViewController()
                let navigationController = UINavigationController(rootViewController: eventController)

                navigationController.toolbar.isTranslucent = false
                navigationController.toolbar.tintColor = .blue
                navigationController.toolbar.backgroundColor = .white

                flutterViewController.present(navigationController, animated: true, completion: nil)


            } else {
                result(FlutterError(code: self.genericError, message: self.eventNotFoundErrorMessageFormat, details: nil))
            }
        }, result: result)
    }

    public func eventViewController(_ controller: EKEventViewController, didCompleteWith action: EKEventViewAction) {
        controller.dismiss(animated: true, completion: nil)

        if flutterResult != nil {
            switch action {
            case .done:
                flutterResult!(nil)
            case .responded:
                flutterResult!(nil)
            case .deleted:
                flutterResult!(nil)
            @unknown default:
                flutterResult!(nil)
            }
        }
    }

    private func getTopMostViewController() -> UIViewController {
         var topController: UIViewController? = UIApplication.shared.keyWindow?.rootViewController
         while ((topController?.presentedViewController) != nil) {
           topController = topController?.presentedViewController
         }

         return topController!
    }
}
#endif

extension Date {
    func convert(from initTimeZone: TimeZone, to targetTimeZone: TimeZone) -> Date {
        let delta = TimeInterval(initTimeZone.secondsFromGMT() - targetTimeZone.secondsFromGMT())
        return addingTimeInterval(delta)
    }
}

extension PlatformColor {
    /// sRGB on both platforms. UIColor's component initialiser already is;
    /// NSColor is asked for it by name so a colour written here reads back as
    /// the same integers.
    static func fromSRGB(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) -> PlatformColor {
        #if os(iOS)
        return UIColor(red: red, green: green, blue: blue, alpha: alpha)
        #else
        return NSColor(srgbRed: red, green: green, blue: blue, alpha: alpha)
        #endif
    }

    /// Reads RGBA components, or false when the colour has none.
    private func readComponents(_ red: inout CGFloat, _ green: inout CGFloat, _ blue: inout CGFloat, _ alpha: inout CGFloat) -> Bool {
        #if os(iOS)
        return self.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        #else
        // NSColor.getRed raises an Objective-C exception for a colour that is
        // not in an RGB space (grey, catalog, pattern), so convert first.
        guard let srgb = self.usingColorSpace(.sRGB) else { return false }
        srgb.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return true
        #endif
    }

    func rgb() -> Int? {
        var fRed : CGFloat = 0
        var fGreen : CGFloat = 0
        var fBlue : CGFloat = 0
        var fAlpha: CGFloat = 0
        if readComponents(&fRed, &fGreen, &fBlue, &fAlpha) {
            // Rounded, not truncated (2026-10-26). `Int(x * 255.0)` drops the
            // fraction, so a channel written as n/255 that comes back from
            // CGColor a hair under n read as n - 1: TaskIt saw its own calendar
            // colour as "different" on every pass and rewrote it, and each
            // rewrite posted EKEventStoreChanged. Clamped because getRed on an
            // extended-range colour can return components outside 0...1.
            func channel(_ component: CGFloat) -> Int {
                return min(255, max(0, Int((component * 255.0).rounded())))
            }
            let iRed = channel(fRed)
            let iGreen = channel(fGreen)
            let iBlue = channel(fBlue)
            let iAlpha = channel(fAlpha)

            //  (Bits 24-31 are alpha, 16-23 are red, 8-15 are green, 0-7 are blue).
            let rgb = (iAlpha << 24) + (iRed << 16) + (iGreen << 8) + iBlue
            return rgb
        } else {
            // Could not extract RGBA components:
            return nil
        }
    }

    public convenience init?(hex: String) {
        let r, g, b, a: CGFloat

        if hex.hasPrefix("0x") {
            let start = hex.index(hex.startIndex, offsetBy: 2)
            let hexColor = String(hex[start...])

            if hexColor.count == 8 {
                let scanner = Scanner(string: hexColor)
                var hexNumber: UInt64 = 0

                if scanner.scanHexInt64(&hexNumber) {
                    a = CGFloat((hexNumber & 0xff000000) >> 24) / 255
                    r = CGFloat((hexNumber & 0x00ff0000) >> 16) / 255
                    g = CGFloat((hexNumber & 0x0000ff00) >> 8) / 255
                    b = CGFloat((hexNumber & 0x000000ff)) / 255

                    #if os(iOS)
                    self.init(red: r, green: g, blue: b, alpha: a)
                    #else
                    self.init(srgbRed: r, green: g, blue: b, alpha: a)
                    #endif
                    return
                }
            }
        }

        return nil
    }

}
