package ai.antigem.data.remote.core

import java.io.IOException

/** Rejects hub RPCs locally when the authentication token has not arrived yet. */
internal object CsrfRequestPolicy {
    fun requireToken(token: String): String = token.takeIf { it.isNotBlank() }
        ?: throw IOException("AGY hub CSRF token is not available; request was not sent")
}
