page 88000 "WPT Route List"
{
    Caption = 'Waypoint Wizards', Comment = 'ESP="Asistentes Waypoint"';
    AboutTitle = 'About Waypoint wizards', Comment = 'ESP="Acerca de los asistentes Waypoint"';
    AboutText = 'A Waypoint wizard guides users through the setup pages of any extension, in order. Each step opens a page, checks its fields, shows a help text next to each one and can apply default values. Create one step by step, or let your AI coding assistant fill it in with **Generate with AI**.', Comment = 'ESP="Un asistente Waypoint guía a los usuarios por las páginas de configuración de cualquier extensión, en orden. Cada paso abre una página, comprueba sus campos, muestra un texto de ayuda junto a cada uno y puede aplicar valores por defecto. Cree uno paso a paso, o deje que su asistente de programación con IA lo rellene con **Generar con IA**."';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "WPT Route";
    CardPageId = "WPT Route Card";
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Routes)
            {
                field("Code"; Rec.Code)
                {
                }
                field(Description; Rec.Description)
                {
                }
                field(Enabled; Rec.Enabled)
                {
                }
                field("No. of Waypoints"; Rec."No. of Waypoints")
                {
                }
                field(Completed; Rec.Completed)
                {
                }
                field("Completed At"; Rec."Completed At")
                {
                }
                field("Completed By"; Rec."Completed By")
                {
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            group(Waypoint)
            {
                Caption = 'Waypoint', Comment = 'ESP="Waypoint"';

                action(NewWithWizard)
                {
                    AccessByPermission = tabledata "WPT Route" = I;
                    AboutTitle = 'Start here', Comment = 'ESP="Empiece aquí"';
                    AboutText = 'The step-by-step wizard asks for a code and a welcome text, and then for the steps and the fields to check in each one.', Comment = 'ESP="El asistente paso a paso pide un código y un texto de bienvenida, y después los pasos y los campos que se comprueban en cada uno."';
                    Caption = 'New Wizard Step by Step', Comment = 'ESP="Nuevo asistente paso a paso"';
                    ToolTip = 'Create a new wizard step by step.', Comment = 'ESP="Crea un asistente nuevo paso a paso."';
                    Image = New;
                    RunObject = page "WPT Route Setup Wizard";
                }
                action(EditWithWizard)
                {
                    AccessByPermission = tabledata "WPT Route" = M;
                    Caption = 'Edit Step by Step', Comment = 'ESP="Editar paso a paso"';
                    ToolTip = 'Change the selected wizard step by step.', Comment = 'ESP="Modifica el asistente seleccionado paso a paso."';
                    Image = Edit;

                    trigger OnAction()
                    begin
                        Rec.EditWithWizard();
                        CurrPage.Update(false);
                    end;
                }
                action(StartWizard)
                {
                    AboutTitle = 'Run it', Comment = 'ESP="Ejecútelo"';
                    AboutText = 'Runs the selected wizard. Users can also run it from Assisted Setup, under the Waypoint group.', Comment = 'ESP="Ejecuta el asistente seleccionado. Los usuarios también pueden ejecutarlo desde Configuración asistida, en el grupo Waypoint."';
                    Caption = 'Start Wizard', Comment = 'ESP="Iniciar asistente"';
                    ToolTip = 'Run the selected wizard.', Comment = 'ESP="Ejecuta el asistente seleccionado."';
                    Image = Start;

                    trigger OnAction()
                    begin
                        Rec.RunWizard();
                        CurrPage.Update(false);
                    end;
                }
            }
            group(AI)
            {
                Caption = 'AI and Files', Comment = 'ESP="IA y ficheros"';

                action(GenerateWithAI)
                {
                    AccessByPermission = tabledata "WPT Route" = I;
                    AboutTitle = 'A wizard for your extension with AI', Comment = 'ESP="Un asistente para su extensión con IA"';
                    AboutText = 'Downloads a template with the pages, tables and fields of your extension, and the instructions for your AI coding assistant to turn them into a wizard. Nothing leaves Business Central unless you share the files.', Comment = 'ESP="Descarga una plantilla con las páginas, tablas y campos de su extensión, y las instrucciones para que su asistente de programación con IA las convierta en un asistente. Nada sale de Business Central salvo que usted comparta los ficheros."';
                    Caption = 'Generate with AI', Comment = 'ESP="Generar con IA"';
                    ToolTip = 'Get an empty wizard template and the instructions for your AI coding assistant to fill it in for all the setup pages of your extension.', Comment = 'ESP="Obtiene una plantilla de asistente vacía y las instrucciones para que su asistente de programación con IA la rellene para todas las páginas de configuración de su extensión."';
                    Image = Export;
                    RunObject = page "WPT Route Template";
                }
                action(ExportRoute)
                {
                    Caption = 'Export', Comment = 'ESP="Exportar"';
                    ToolTip = 'Download the selected wizard as a JSON file to import it in another environment.', Comment = 'ESP="Descarga el asistente seleccionado como fichero JSON para importarlo en otro entorno."';
                    Image = Export;

                    trigger OnAction()
                    var
                        RouteExchange: Codeunit "WPT Route Exchange";
                    begin
                        RouteExchange.ExportRoute(Rec);
                    end;
                }
                action(ImportRoute)
                {
                    AccessByPermission = tabledata "WPT Route" = IMD;
                    AboutTitle = 'Move wizards between environments', Comment = 'ESP="Mueva asistentes entre entornos"';
                    AboutText = 'Imports a wizard exported from another environment, or completed by your AI assistant. The wizard is always disabled and must be reviewed before you enable it.', Comment = 'ESP="Importa un asistente exportado desde otro entorno, o completado por su asistente de IA. El asistente siempre queda deshabilitado y debe revisarse antes de habilitarlo."';
                    Caption = 'Import', Comment = 'ESP="Importar"';
                    ToolTip = 'Import a wizard from a JSON file exported from Waypoint.', Comment = 'ESP="Importa un asistente desde un fichero JSON exportado desde Waypoint."';
                    Image = Import;

                    trigger OnAction()
                    var
                        RouteExchange: Codeunit "WPT Route Exchange";
                        RouteCode: Code[20];
                    begin
                        RouteCode := RouteExchange.ImportRoute();
                        if RouteCode <> '' then
                            Message(RouteImportedMsg, RouteCode);
                        CurrPage.Update(false);
                    end;
                }
            }
        }
        area(Promoted)
        {
            // The main action of the app is promoted on its own, outside the groups, so it is always visible.
            actionref(StartWizard_Promoted; StartWizard)
            {
            }
            group(Category_Process)
            {
                Caption = 'Process', Comment = 'ESP="Inicio"';

                actionref(NewWithWizard_Promoted; NewWithWizard)
                {
                }
                actionref(EditWithWizard_Promoted; EditWithWizard)
                {
                }
            }
            group(Category_AI)
            {
                Caption = 'AI and Files', Comment = 'ESP="IA y ficheros"';

                actionref(GenerateWithAI_Promoted; GenerateWithAI)
                {
                }
                actionref(ExportRoute_Promoted; ExportRoute)
                {
                }
                actionref(ImportRoute_Promoted; ImportRoute)
                {
                }
            }
        }
    }

    var
        RouteImportedMsg: Label 'The wizard %1 has been imported and is disabled until you review it.', Comment = 'ESP="Se ha importado el asistente %1 y está deshabilitado hasta que lo revise.", %1 = Route code';

    trigger OnOpenPage()
    var
        WPTNotifications: Codeunit "WPT Notifications";
    begin
        WPTNotifications.ShowListNotifications();
    end;
}
