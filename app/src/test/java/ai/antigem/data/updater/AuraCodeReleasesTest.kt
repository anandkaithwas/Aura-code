package ai.antigem.data.updater

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class AuraCodeReleasesTest {
    private val base = "https://github.com/anandkaithwas/Aura-code/releases/download/v2.1.0"

    @Test
    fun eachKindOfBuildGetsItsOwnFile() {
        assertEquals("$base/Aura-Code-v2.1.0.apk", AuraCodeReleases.apkUrl("2.1.0", "", debug = false))
        assertEquals("$base/Aura-Code-v2.1.0-chroot.apk", AuraCodeReleases.apkUrl("2.1.0", "-chroot", debug = false))
        assertEquals("$base/Aura-Code-v2.1.0-debug.apk", AuraCodeReleases.apkUrl("2.1.0", "", debug = true))
        assertTrue(AuraCodeReleases.isOwn(AuraCodeReleases.apkUrl("2.1.0", "", debug = false)))
    }

    @Test
    fun antiGemApksAreRefused() {
        assertFalse(AuraCodeReleases.isOwn("https://github.com/antigem/antigem/releases/download/v2.1.0/AntiGem-v2.1.0.apk"))
        assertFalse(AuraCodeReleases.isOwn("https://example.com/?u=$base/Aura-Code-v2.1.0.apk"))
        assertFalse(AuraCodeReleases.isOwn(""))
    }

    @Test
    fun anAntiGemVersionWithoutAnAuraCodeBuildHasNothingToInstall() {
        val info = AppUpdateInfo(200, "2.1.0", 162, "2.0.9", downloadUrl = "", changelog = emptyList())
        assertFalse(info.canInstall)
        assertTrue(info.copy(downloadUrl = "$base/Aura-Code-v2.1.0.apk").canInstall)
    }
}
