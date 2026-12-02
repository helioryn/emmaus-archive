package com.btaylor.emmaus.data

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder
import java.io.File

class UserStoreTest {
    @get:Rule
    val temp = TemporaryFolder()

    @Test
    fun savedNotesAndSettingsReloadFromDisk() {
        val file = File(temp.root, "user.json")
        val first = UserStore(file)
        first.saveNote(43, 1, 1, "  In the beginning  ")
        first.setSetting("fontSize", "22")

        assertTrue(first.save())
        val second = UserStore(file)

        assertEquals("In the beginning", second.note(43, 1, 1))
        assertEquals("22", second.setting("fontSize"))
        assertNull(second.readError)
        assertNull(second.saveError)
    }

    @Test
    fun unreadableFileIsKeptAsCopyAndReported() {
        val file = File(temp.root, "user.json")
        file.writeText("{not valid json")

        val store = UserStore(file)

        assertNotNull(store.readError)
        assertTrue(store.readError!!.contains("copy was kept"))
        val copies = temp.root.listFiles { f -> f.name.startsWith("user.json.unreadable-") }.orEmpty()
        assertEquals(1, copies.size)
        assertEquals("{not valid json", copies.single().readText())
        assertNull(store.note(43, 1, 1))
    }

    @Test
    fun dismissingReadErrorClearsIt() {
        val file = File(temp.root, "user.json")
        file.writeText("[")
        val store = UserStore(file)

        store.dismissReadError()

        assertNull(store.readError)
    }

    @Test
    fun failedSaveIsReportedAndRetrySucceedsOnceStorageReturns() {
        val dir = File(temp.root, "missing")
        val file = File(dir, "user.json")
        val store = UserStore(file)

        store.saveNote(43, 1, 1, "Kept in memory")

        assertNotNull(store.saveError)
        assertEquals("Kept in memory", store.note(43, 1, 1))

        dir.mkdirs()
        assertTrue(store.retrySave())

        assertNull(store.saveError)
        assertEquals("Kept in memory", UserStore(file).note(43, 1, 1))
    }

    @Test
    fun importRejectsInvalidJsonWithoutTouchingData() {
        val store = UserStore(File(temp.root, "user.json"))
        store.saveNote(43, 1, 1, "Mine")

        assertFalse(store.importJson("definitely not json"))

        assertEquals("Mine", store.note(43, 1, 1))
        assertNull(store.saveError)
    }

    @Test
    fun importRestoresExportedNotes() {
        val source = UserStore(File(temp.root, "source.json"))
        source.saveNote(43, 1, 1, "From backup")
        val backup = source.exportJson()

        val target = UserStore(File(temp.root, "target.json"))

        assertTrue(target.importJson(backup))
        assertEquals("From backup", target.note(43, 1, 1))
    }
}
