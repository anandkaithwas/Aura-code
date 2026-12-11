package ai.antigem.data.remote

/**
 * A status-monitor transport disconnect is not evidence that the separately managed AGY hub stopped.
 * Keep the last hub snapshot (including its CSRF token) until an authoritative status update arrives.
 */
internal object HubMonitorDisconnectPolicy {
    internal data class Result(
        val bridgeConnected: Boolean,
        val hubStatus: AgyHubStatus
    )

    fun onDisconnect(lastKnownHubStatus: AgyHubStatus): Result =
        Result(bridgeConnected = false, hubStatus = lastKnownHubStatus)
}
