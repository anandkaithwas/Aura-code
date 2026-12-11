package ai.antigem.data.remote

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Test

class HubMonitorDisconnectPolicyTest {
    @Test
    fun disconnectPreservesLastKnownHubStatusAndCsrfToken() {
        val current = AgyHubStatus(
            status = "online",
            port = "1235",
            csrfToken = "valid-csrf-token",
            error = null,
            logs = listOf("hub ready")
        )

        val result = HubMonitorDisconnectPolicy.onDisconnect(current)

        assertFalse(result.bridgeConnected)
        assertEquals("online", result.hubStatus.status)
        assertEquals("1235", result.hubStatus.port)
        assertEquals("valid-csrf-token", result.hubStatus.csrfToken)
        assertEquals(listOf("hub ready"), result.hubStatus.logs)
    }

    @Test
    fun disconnectPreservesStartingStateRatherThanInventingHubShutdown() {
        val current = AgyHubStatus(status = "starting", csrfToken = null)

        val result = HubMonitorDisconnectPolicy.onDisconnect(current)

        assertFalse(result.bridgeConnected)
        assertEquals("starting", result.hubStatus.status)
    }

    @Test
    fun disconnectPreservesConfirmedStoppedState() {
        val current = AgyHubStatus(status = "stopped")

        val result = HubMonitorDisconnectPolicy.onDisconnect(current)

        assertFalse(result.bridgeConnected)
        assertEquals("stopped", result.hubStatus.status)
    }
}

    @Test
    fun reconnectRequiresFreshHubSnapshotButRetainsCachedCsrfToken() {
        val lastKnown = AgyHubStatus(
            status = "online",
            port = "1235",
            csrfToken = "valid-csrf-token",
            logs = listOf("hub ready")
        )

        val reconnecting = HubMonitorDisconnectPolicy.onBridgeConnected(lastKnown)

        assertEquals("starting", reconnecting.status)
        assertEquals("valid-csrf-token", reconnecting.csrfToken)
        assertEquals("1235", reconnecting.port)
        assertEquals(listOf("hub ready"), reconnecting.logs)
    }
