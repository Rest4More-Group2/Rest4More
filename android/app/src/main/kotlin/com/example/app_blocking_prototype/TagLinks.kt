package com.example.app_blocking_prototype

import android.content.Context
import android.net.Uri
import android.content.Intent
import android.widget.Toast
import java.util.UUID

object TagLinks {
    private const val TAG_HOST = "tap.bartvangestel.nl"

    fun isValidUuid(value: String): Boolean =
        try { UUID.fromString(value).toString() == value } catch (e: IllegalArgumentException) { false }

    fun parseTagUuid(uri: Uri?): String? {
        if (uri == null) return null
        if (uri.scheme != "https" || uri.host != TAG_HOST) return null
        val segments = uri.pathSegments
        if (segments.size != 2 || segments[0] != "t") return null
        val id = segments[1].lowercase()
        return if (isValidUuid(id)) id else null
    }

    /** Toggles blocking if [uri] is a link of a paired tag. */
    fun handle(context: Context, uri: Uri?) {
        val uuid = parseTagUuid(uri) ?: return
        val prefs = context.getSharedPreferences("app_blocker_prefs", Context.MODE_PRIVATE)
        val known = prefs.getStringSet("knownTags", emptySet()) ?: emptySet()

        if (uuid !in known) {
            Toast.makeText(context, context.getString(R.string.tag_unknown), Toast.LENGTH_LONG).show()
            return
        }

        // Tijdens het vaste tijdvenster is de tag (als de gebruiker dat wil) een
        // pauzeknop: tikken laat de app vragen hoe lang, nog eens tikken zet de
        // apps eerder weer dicht.
        val now = System.currentTimeMillis()
        when (FixedWindow.toggleFromTag(prefs, now)) {
            FixedWindow.TagResult.BREAK_REQUESTED -> {
                // De app vraagt hoe lang de pauze duurt; zie fixed_window_screen.dart.
                context.startActivity(
                    Intent(context, MainActivity::class.java).addFlags(
                        Intent.FLAG_ACTIVITY_NEW_TASK or
                            Intent.FLAG_ACTIVITY_CLEAR_TOP or
                            Intent.FLAG_ACTIVITY_SINGLE_TOP
                    )
                )
                return
            }
            FixedWindow.TagResult.RESUMED -> {
                Toast.makeText(context, context.getString(R.string.window_resumed), Toast.LENGTH_SHORT).show()
                return
            }
            FixedWindow.TagResult.NOT_ACTIVE -> {}
        }

        val newState = !prefs.getBoolean("isBlocking", false)
        val edit = prefs.edit().putBoolean("isBlocking", newState)
        // Een tag blokkeert alleen de eigen apps van het Tag-moment, niet de
        // lijst van het moment dat eerder blokkeerde.
        if (newState) {
            edit.putStringSet("blockedPackages", prefs.getStringSet("tagPackages", emptySet()) ?: emptySet())
        }
        edit.apply()
        Toast.makeText(
            context,
            context.getString(if (newState) R.string.blocking_on else R.string.blocking_off),
            Toast.LENGTH_SHORT
        ).show()
    }
}
