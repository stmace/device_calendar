package com.builttoroam.devicecalendar.common

class ErrorCodes {
    companion object {
        const val INVALID_ARGUMENT: String = "400"
        const val EVENT_HAS_PARTICIPANTS: String = "403"
        const val AMBIGUOUS_EVENT: String = "409"
        const val NOT_FOUND: String = "404"
        const val NOT_ALLOWED: String = "405"
        const val NOT_AUTHORIZED: String = "401"
        const val UNSYNCED_SERIES: String = "501"
        const val NOT_SUPPORTED: String = "501"
        const val EVENT_REPEATS: String = "422"
        const val GENERIC_ERROR: String = "500"
    }
}
