page 88013 "WPT Route Template"
{
    Caption = 'Generate a Wizard with AI', Comment = 'ESP="Generar un asistente con IA"';
    AboutTitle = 'About generating a wizard with AI', Comment = 'ESP="Acerca de generar un asistente con IA"';
    AboutText = 'Waypoint does not call any AI. It gives you a template with the IDs of your extension and the instructions for your own AI coding assistant, and you import what it writes. Follow the four steps below.', Comment = 'ESP="Waypoint no llama a ninguna IA. Le da una plantilla con los IDs de su extensión y las instrucciones para su propio asistente de programación con IA, y usted importa lo que escriba. Siga los cuatro pasos de abajo."';
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(BeforeYouStart)
            {
                Caption = 'Before You Start', Comment = 'ESP="Antes de empezar"';

                group(Privacy)
                {
                    Caption = 'Your Data Stays in Business Central', Comment = 'ESP="Sus datos no salen de Business Central"';
                    InstructionalText = 'Waypoint does not send anything outside Business Central and does not connect to any AI service. The template only contains metadata (IDs, names and captions of pages, tables and fields), never business records such as customers, entries or amounts. Both files are downloaded to your device only, and you decide whether to share them with an AI coding assistant.', Comment = 'ESP="Waypoint no envía nada fuera de Business Central ni se conecta a ningún servicio de IA. La plantilla solo contiene metadatos (IDs, nombres y títulos de páginas, tablas y campos), nunca registros de negocio como clientes, movimientos o importes. Los dos ficheros se descargan únicamente en su equipo, y usted decide si los comparte con un asistente de programación con IA."';
                }
                group(Costs)
                {
                    Caption = 'AI Costs and Results', Comment = 'ESP="Costes y resultados de la IA"';
                    InstructionalText = 'Waypoint does not include, sell or pay for any AI service. Using these instructions with an AI coding assistant may consume tokens, requests or credits of your own subscription. Those costs, the terms of the assistant and the wizard it produces are your responsibility, and Waypoint is not liable for them. Always review the imported wizard before you enable it.', Comment = 'ESP="Waypoint no incluye, vende ni paga ningún servicio de IA. Usar estas instrucciones con un asistente de programación con IA puede consumir tokens, peticiones o créditos de su propia suscripción. Esos costes, las condiciones del asistente y el asistente que genere son responsabilidad suya, y Waypoint no se hace responsable de ellos. Revise siempre el asistente importado antes de habilitarlo."';
                }
                group(Acceptance)
                {
                    ShowCaption = false;

                    field(TermsAcceptedField; TermsAccepted)
                    {
                        Caption = 'I accept these conditions', Comment = 'ESP="Acepto estas condiciones"';
                        ToolTip = 'Specifies that you accept the conditions above. The steps of this page are available only after you accept them, and your choice is remembered for your next sessions.', Comment = 'ESP="Especifica que acepta las condiciones anteriores. Los pasos de esta página solo están disponibles cuando las acepta, y su elección se recuerda para las próximas sesiones."';

                        trigger OnValidate()
                        begin
                            SaveTermsAccepted();
                        end;
                    }
                }
            }
            group(Steps)
            {
                Caption = 'Steps', Comment = 'ESP="Pasos"';

                group(Step1)
                {
                    Caption = '1. Choose the Extension', Comment = 'ESP="1. Elija la extensión"';
                    InstructionalText = 'Choose the installed extension you want to configure. The template lists its pages, tables and fields, and the usual standard setup pages, so that your AI coding assistant does not need to look up IDs.', Comment = 'ESP="Elija la extensión instalada que quiere configurar. La plantilla incluye sus páginas, tablas y campos, y las páginas de configuración estándar habituales, para que su asistente de programación con IA no tenga que buscar IDs."';

                    field(ExtensionField; ExtensionName)
                    {
                        Enabled = TermsAccepted;
                        Caption = 'Extension', Comment = 'ESP="Extensión"';
                        ToolTip = 'Specifies the installed extension to configure. Choose the field to select it.', Comment = 'ESP="Especifica la extensión instalada que se quiere configurar. Pulse el campo para seleccionarla."';
                        Editable = false;

                        trigger OnAssistEdit()
                        begin
                            SelectExtension();
                        end;
                    }
                }
                group(Step2)
                {
                    Caption = '2. Download Both Files', Comment = 'ESP="2. Descargue los dos ficheros"';
                    InstructionalText = 'Save both files in the root folder of the AL project of that extension.', Comment = 'ESP="Guarde los dos ficheros en la carpeta raíz del proyecto AL de esa extensión."';

                    field(TemplateLink; TemplateFileTxt)
                    {
                        Enabled = TermsAccepted;
                        Caption = 'Template', Comment = 'ESP="Plantilla"';
                        ToolTip = 'Specifies the empty template to fill in. Choose it to download it.', Comment = 'ESP="Especifica la plantilla vacía que hay que rellenar. Púlsela para descargarla."';
                        Editable = false;

                        trigger OnDrillDown()
                        begin
                            ExportTemplate();
                        end;
                    }
                    field(PromptLink; PromptFileTxt)
                    {
                        Enabled = TermsAccepted;
                        Caption = 'AI Instructions', Comment = 'ESP="Instrucciones IA"';
                        ToolTip = 'Specifies the instructions for your AI coding assistant. Choose them to download them.', Comment = 'ESP="Especifica las instrucciones para su asistente de programación con IA. Púlselas para descargarlas."';
                        Editable = false;

                        trigger OnDrillDown()
                        begin
                            RouteExchange.ExportPrompt();
                        end;
                    }
                }
                group(Step3)
                {
                    Caption = '3. Ask Your AI Assistant', Comment = 'ESP="3. Pídaselo a su asistente de IA"';
                    InstructionalText = 'Open your AI coding assistant (GitHub Copilot, Claude Code or similar) in that project and ask it to follow the instructions in waypoint-prompt.md. You can read them at the bottom of this page.', Comment = 'ESP="Abra su asistente de programación con IA (GitHub Copilot, Claude Code o similar) en ese proyecto y pídale que siga las instrucciones de waypoint-prompt.md. Puede leerlas al final de esta página."';
                }
                group(Step4)
                {
                    Caption = '4. Import the Wizard', Comment = 'ESP="4. Importe el asistente"';
                    InstructionalText = 'Import the completed waypoint-template.json. The wizard arrives disabled, so you can review it on the Waypoint Wizards page before you enable it.', Comment = 'ESP="Importe el waypoint-template.json completado. El asistente llega deshabilitado, así que puede revisarlo en la página Asistentes Waypoint antes de habilitarlo."';

                    field(ImportLink; ImportLinkTxt)
                    {
                        Enabled = TermsAccepted;
                        Caption = 'Completed Template', Comment = 'ESP="Plantilla completada"';
                        ToolTip = 'Specifies the action that imports the completed template. Choose it to select the file.', Comment = 'ESP="Especifica la acción que importa la plantilla completada. Púlsela para seleccionar el fichero."';
                        Editable = false;

                        trigger OnDrillDown()
                        begin
                            ImportRoute();
                        end;
                    }
                }
            }
            group(InstructionsHeader)
            {
                Caption = 'AI Instructions (waypoint-prompt.md)', Comment = 'ESP="Instrucciones IA (waypoint-prompt.md)"';

                field(InstructionsField; InstructionsHtml)
                {
                    ShowCaption = false;
                    MultiLine = true;
                    Editable = false;
                    ExtendedDatatype = RichContent;
                    ToolTip = 'Specifies the instructions that your AI coding assistant follows to fill in the template.', Comment = 'ESP="Especifica las instrucciones que sigue su asistente de programación con IA para rellenar la plantilla."';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ExportTemplateAction)
            {
                Enabled = TermsAccepted;
                Caption = 'Export Template', Comment = 'ESP="Exportar plantilla"';
                ToolTip = 'Download waypoint-template.json, an empty wizard in JSON format for your AI coding assistant to fill in.', Comment = 'ESP="Descarga waypoint-template.json, un asistente vacío en formato JSON para que lo rellene su asistente de programación con IA."';
                Image = Export;

                trigger OnAction()
                begin
                    ExportTemplate();
                end;
            }
            action(ExportPromptAction)
            {
                Enabled = TermsAccepted;
                Caption = 'Export AI Instructions', Comment = 'ESP="Exportar instrucciones IA"';
                ToolTip = 'Download waypoint-prompt.md with the instructions shown on this page.', Comment = 'ESP="Descarga waypoint-prompt.md con las instrucciones que se muestran en esta página."';
                Image = Export;

                trigger OnAction()
                begin
                    RouteExchange.ExportPrompt();
                end;
            }
            action(ImportRouteAction)
            {
                Enabled = TermsAccepted;
                Caption = 'Import Wizard', Comment = 'ESP="Importar asistente"';
                ToolTip = 'Import the completed waypoint-template.json.', Comment = 'ESP="Importa el waypoint-template.json completado."';
                Image = Import;

                trigger OnAction()
                begin
                    ImportRoute();
                end;
            }
        }
        area(Promoted)
        {
            group(Category_Process)
            {
                Caption = 'Process', Comment = 'ESP="Inicio"';

                actionref(ExportTemplate_Promoted; ExportTemplateAction)
                {
                }
                actionref(ExportPrompt_Promoted; ExportPromptAction)
                {
                }
                actionref(ImportRoute_Promoted; ImportRouteAction)
                {
                }
            }
        }
    }

    var
        RouteExchange: Codeunit "WPT Route Exchange";
        SelectedAppId: Guid;
        TermsAccepted: Boolean;
        ExtensionName: Text;
        InstructionsHtml: Text;
        TemplateFileTxt: Label 'waypoint-template.json', Locked = true;
        TermsAcceptedKeyTxt: Label 'WPT AI Terms Accepted', Locked = true;
        PromptFileTxt: Label 'waypoint-prompt.md', Locked = true;
        ImportLinkTxt: Label 'Import...', Comment = 'ESP="Importar..."';
        NoExtensionQst: Label 'You have not chosen an extension, so the template only lists the standard setup pages. Do you want to continue?', Comment = 'ESP="No ha elegido ninguna extensión, así que la plantilla solo incluirá las páginas de configuración estándar. ¿Desea continuar?"';
        RouteImportedMsg: Label 'The wizard %1 has been imported. It is disabled until you review it and enable it.', Comment = 'ESP="Se ha importado el asistente %1. Está deshabilitado hasta que lo revise y lo habilite.", %1 = Route code';

    trigger OnOpenPage()
    var
        TypeHelper: Codeunit "Type Helper";
    begin
        // Stored per user in isolated storage, so it is remembered across sessions without a setup table.
        TermsAccepted := IsolatedStorage.Contains(TermsAcceptedKeyTxt, DataScope::User);
        // The rich content field renders HTML, so escape the text and turn line breaks into <br>.
        InstructionsHtml := RouteExchange.GetTemplatePrompt();
        InstructionsHtml := InstructionsHtml.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;');
        InstructionsHtml := InstructionsHtml.Replace(TypeHelper.CRLFSeparator(), '<br>');
    end;

    local procedure SaveTermsAccepted()
    begin
        if TermsAccepted then
            IsolatedStorage.Set(TermsAcceptedKeyTxt, Format(CurrentDateTime(), 0, 9), DataScope::User)
        else
            if IsolatedStorage.Contains(TermsAcceptedKeyTxt, DataScope::User) then
                IsolatedStorage.Delete(TermsAcceptedKeyTxt, DataScope::User);
        CurrPage.Update(false);
    end;

    local procedure ExportTemplate()
    begin
        if IsNullGuid(SelectedAppId) then
            if not Confirm(NoExtensionQst) then
                exit;
        RouteExchange.ExportTemplate(SelectedAppId);
    end;

    local procedure ImportRoute()
    var
        RouteCode: Code[20];
    begin
        RouteCode := RouteExchange.ImportRoute();
        if RouteCode <> '' then
            Message(RouteImportedMsg, RouteCode);
    end;

    local procedure SelectExtension()
    var
        InstalledApp: Record "NAV App Installed App";
        TempNameValueBuffer: Record "Name/Value Buffer" temporary;
        NameValueLookup: Page "Name/Value Lookup";
    begin
        // Microsoft apps are not the target of a Waypoint route: they have their own assisted setups.
        InstalledApp.SetFilter(Publisher, '<>%1', 'Microsoft');
        InstalledApp.SetCurrentKey(Name);
        InstalledApp.SetLoadFields(Name, Publisher, "App ID");
        if InstalledApp.FindSet() then
            repeat
                NameValueLookup.AddItem(CopyStr(InstalledApp.Name, 1, 250), CopyStr(InstalledApp.Publisher, 1, 250));
            until InstalledApp.Next() = 0;

        NameValueLookup.LookupMode(true);
        if NameValueLookup.RunModal() <> Action::LookupOK then
            exit;
        NameValueLookup.GetRecord(TempNameValueBuffer);

        InstalledApp.SetRange(Name, TempNameValueBuffer.Name);
        InstalledApp.SetRange(Publisher, TempNameValueBuffer.Value);
        if InstalledApp.FindFirst() then begin
            SelectedAppId := InstalledApp."App ID";
            ExtensionName := InstalledApp.Name;
        end;
    end;
}
