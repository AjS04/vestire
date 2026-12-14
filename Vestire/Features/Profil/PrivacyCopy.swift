/// The promises on Datenschutz (Flow-22). Change them only together with the code they describe.
/// Decided on 14 Dec 2026: the text names Apple's city search and the iCloud backup (see docs/design-specs.md R9).
enum PrivacyCopy {
    static let promise = "Deine Selfies bleiben auf deinem iPhone. Die Farbanalyse erfolgt direkt auf deinem Gerät."
    static let selfie = "Dein Selfie wird nur lokal verarbeitet, nie hochgeladen und nicht für das Training von Modellen genutzt. Vestire lädt dein Farbprofil nicht hoch."
    static let weather = "Für das Wetter wird nur ein auf etwa 10 km gerundeter Standort oder die von dir gewählte Stadt an den Wetterdienst Bright Sky übermittelt – niemals dein Selfie. Suchst du selbst nach einer Stadt, geht dein Suchbegriff an Apple."
    static let retention = "Alle Daten bleiben auf deinem iPhone, bis du sie hier löschst oder die App entfernst. Nutzt du iCloud-Backup, sind sie auch in deinem Backup enthalten. Selfies werden nie gespeichert."
    static let deletion = "Entferne Selfies und Farbprofil von diesem iPhone. Deine Kleidung bleibt erhalten. Alle App-Daten kannst du separat löschen; vorher fragen wir zur Bestätigung."
}
