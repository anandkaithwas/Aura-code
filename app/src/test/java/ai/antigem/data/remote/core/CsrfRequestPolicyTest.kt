package ai.antigem.data.remote.core

import java.io.IOException
import org.junit.Assert.assertEquals
import org.junit.Assert.fail
import org.junit.Test

class CsrfRequestPolicyTest {
    @Test
    fun acceptsRealToken() {
        assertEquals("real-token", CsrfRequestPolicy.requireToken("real-token"))
    }

    @Test
    fun rejectsMissingTokenInsteadOfSubstitutingPlaceholder() {
        try {
            CsrfRequestPolicy.requireToken("")
            fail("A request must not be sent without the hub CSRF token")
        } catch (expected: IOException) {
            assertEquals("AGY hub CSRF token is not available; request was not sent", expected.message)
        }
    }

    @Test
    fun rejectsWhitespaceToken() {
        try {
            CsrfRequestPolicy.requireToken("   ")
            fail("Whitespace is not a valid CSRF token")
        } catch (_: IOException) {
            // expected
        }
    }
}
