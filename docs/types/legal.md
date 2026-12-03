# Legal documents

The terms, privacy policy and about page.

[← All areas](README.md)

```mermaid
classDiagram
    direction LR
    class LegalAcceptanceSection["LegalAcceptanceSection"] {
        <<struct>>
        acceptedTermsOfService: Bool
        acceptedPrivacyPolicy: Bool
        presentedDocument: LegalDocument?
    }
    class LegalDocument["LegalDocument"] {
        <<enum>>
        id: Self
        title: LocalizedStringKey
        url: URL?
        case termsOfService
        case privacyPolicy
        case about
    }
    class LegalDocumentRoute["LegalDocumentRoute"] {
        <<struct>>
        document: LegalDocument
    }
    class LegalDocumentScene["LegalDocumentScene"] {
        <<struct>>
        document: LegalDocument
    }
    class LegalDocumentSheetViewModifier["LegalDocumentSheetViewModifier"] {
        <<struct>>
        document: LegalDocument?
    }
    LegalAcceptanceSection --> LegalDocument : presentedDocument
    LegalDocumentRoute --> LegalDocument : document
    LegalDocumentScene --> LegalDocument : document
    LegalDocumentSheetViewModifier --> LegalDocument : document
```

| Type | Kind | Conforms to | Description |
| --- | --- | --- | --- |
| [`LegalAcceptanceSection`](../../App/Features/Legal/LegalAcceptanceSection.swift) | struct | View | The toggles to accept the terms of service and to confirm having read the privacy policy, each linking to its document. |
| [`LegalDocument`](../../App/Features/Legal/LegalDocument.swift) | enum | Identifiable | – |
| [`LegalDocumentRoute`](../../App/Features/Legal/LegalDocumentRoute.swift) | struct | RouteProtocol | – |
| [`LegalDocumentScene`](../../App/Features/Legal/LegalDocumentScene.swift) | struct | View | – |
| [`LegalDocumentSheetViewModifier`](../../App/Features/Legal/LegalDocumentSheetViewModifier.swift) | struct | ViewModifier | – |
