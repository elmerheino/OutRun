# Setup

The setup shown on first launch.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class LegalAcceptance["LegalAcceptance"] {
        <<enum>>
        currentVersion: Int
    }
    class SetupPageDetailRow["SetupPageDetailRow"] {
        <<struct>>
        symbolWidth: CGFloat
        systemImage: String
        titleKey: LocalizedStringKey
        messageKey: LocalizedStringKey?
    }
    class SetupPageHeader["SetupPageHeader"] {
        <<struct>>
        symbol: ❨❩ → Symbol
        titleKey: LocalizedStringKey
        messageKey: LocalizedStringKey?
    }
    class SetupPageSymbol["SetupPageSymbol"] {
        <<struct>>
        size: CGFloat
        image: Image
    }
    class SetupPageView["SetupPageView"] {
        <<struct>>
        symbol: ❨❩ → Symbol
        titleKey: LocalizedStringKey
        messageKey: LocalizedStringKey?
        content: ❨❩ → Content
    }
    class SetupProfileDraft["SetupProfileDraft"] {
        <<struct>>
        name: String
        birthdate: Date?
        weight: Measurement~UnitMass~?
        sex: Sex?
        trimmedName: String
        isComplete: Bool
        birthday: Day?
        weightInKilograms: Double?
    }
    class SetupProfileForm["SetupProfileForm"] {
        <<struct>>
        draft: SetupProfileDraft
        unitSystem: Binding~UnitSystem~?
        weightUnit: UnitMass
        defaultBirthdate: Date
    }
    class SetupScene["SetupScene"] {
        <<struct>>
        locale
        logoHeight: CGFloat
        page: Page
        acceptedTermsOfService: Bool
        acceptedPrivacyPolicy: Bool
        legalAcceptanceDate: Date?
        presentedLegalDocument: LegalDocument?
        draft: SetupProfileDraft
        unitSystem: UnitSystem
        healthImportMode: SyncMode
        saveToHealth: Bool
        loading: Bool
        error: Error?
        initDate
        … 1 more
    }
    class SetupScene_Page["SetupScene.Page"] {
        <<enum>>
        case welcome
        case legal
        case profile
        case appleHealth
        case ready
    }
    class UnitSystem["UnitSystem"] {
        <<enum>>
        description: String
        case system
        case metric
        case imperial
    }
    class Sex["Sex"] {
        <<Core: model>>
    }
    class Day["Day"] {
        <<Core: model>>
    }
    class LegalDocument["LegalDocument"] {
        <<Legal documents>>
    }
    class SyncMode["SyncMode"] {
        <<Core: sync>>
    }
    class HealthSyncService["HealthSyncService"] {
        <<Core: sync>>
    }
    SetupProfileDraft --> Sex : sex
    SetupProfileDraft --> Day : birthday
    SetupProfileForm --> SetupProfileDraft : draft
    SetupProfileForm --> UnitSystem : unitSystem
    SetupScene --> SetupScene_Page : page
    SetupScene --> LegalDocument : presentedLegalDocument
    SetupScene --> SetupProfileDraft : draft
    SetupScene --> UnitSystem : unitSystem
    SetupScene --> SyncMode : healthImportMode
    SetupScene --> HealthSyncService : healthSyncService
    SetupScene *-- SetupScene_Page
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`LegalAcceptance`](../../App/Features/Setup/LegalAcceptance.swift) | enum | – | The revision of the terms of service and privacy policy the app currently presents. |
| [`SetupPageDetailRow`](../../App/Features/Setup/SetupPageDetailRow.swift) | struct | View | – |
| [`SetupPageHeader`](../../App/Features/Setup/SetupPageHeader.swift) | struct | View | – |
| [`SetupPageSymbol`](../../App/Features/Setup/SetupPageSymbol.swift) | struct | View | – |
| [`SetupPageView`](../../App/Features/Setup/SetupPageView.swift) | struct | View | – |
| [`SetupProfileDraft`](../../App/Features/Setup/SetupProfileDraft.swift) | struct | – | – |
| [`SetupProfileForm`](../../App/Features/Setup/SetupProfileForm.swift) | struct | View | – |
| [`SetupScene`](../../App/Features/Setup/SetupScene.swift) | struct | View | – |
| [`SetupScene.Page`](../../App/Features/Setup/SetupScene.swift) | enum | Hashable, CaseIterable | – |
| [`UnitSystem`](../../App/Features/Setup/UnitSystem.swift) | enum | CaseIterable, CustomStringConvertible, Hashable | A coarse choice of measurement units offered during setup, in place of the individual unit preferences found in the settings. |
