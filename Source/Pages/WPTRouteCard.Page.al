page 88001 "WPT Route Card"
{
    Caption = 'Waypoint Wizard', Comment = 'ESP="Asistente Waypoint"';
    AboutTitle = 'About wizard details', Comment = 'ESP="Acerca de los detalles del asistente"';
    AboutText = 'Describe the wizard, add its steps and, for the selected step, the fields to check below. Choose **Start Wizard** to see it as your users will.', Comment = 'ESP="Describa el asistente, añada sus pasos y, para el paso seleccionado, los campos que se comprueban debajo. Pulse **Iniciar asistente** para verlo como lo verán sus usuarios."';
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "WPT Route";

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General', Comment = 'ESP="General"';

                field("Code"; Rec.Code)
                {
                }
                field(Description; Rec.Description)
                {
                }
                field("Instructional Text"; Rec."Instructional Text")
                {
                    AboutTitle = 'The welcome text', Comment = 'ESP="El texto de bienvenida"';
                    AboutText = 'Users read this text on the first page of the wizard. Explain what they are going to set up and why.', Comment = 'ESP="Los usuarios leen este texto en la primera página del asistente. Explique qué van a configurar y por qué."';
                    MultiLine = true;
                }
                field(Enabled; Rec.Enabled)
                {
                }
            }
            part(Waypoints; "WPT Waypoint Subpage")
            {
                AboutTitle = 'The steps', Comment = 'ESP="Los pasos"';
                AboutText = 'Each step can open a page, check fields of a table, or both. Steps run in the order of Step No.', Comment = 'ESP="Cada paso puede abrir una página, comprobar campos de una tabla, o ambas cosas. Los pasos se ejecutan en el orden de Nº paso."';
                Caption = 'Waypoints', Comment = 'ESP="Pasos"';
                SubPageLink = "Route Code" = field(Code);
                UpdatePropagation = Both;
            }
            part(WaypointFields; "WPT Waypoint Field Subpage")
            {
                AboutTitle = 'Fields of the step', Comment = 'ESP="Campos del paso"';
                AboutText = 'For the step selected above, choose the fields to check, the help text users see next to each one, and the default value that Apply Defaults writes when the field is blank.', Comment = 'ESP="Para el paso seleccionado arriba, elija los campos que se comprueban, el texto de ayuda que ven los usuarios junto a cada uno y el valor por defecto que escribe Aplicar valores por defecto cuando el campo está vacío."';
                Provider = Waypoints;
                SubPageLink = "Route Code" = field("Route Code"), "Step No." = field("Step No.");
                UpdatePropagation = Both;
            }
            group(Completion)
            {
                Caption = 'Completion', Comment = 'ESP="Finalización"';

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

                action(StartWizard)
                {
                    Caption = 'Start Wizard', Comment = 'ESP="Iniciar asistente"';
                    ToolTip = 'Run this wizard.', Comment = 'ESP="Ejecuta este asistente."';
                    Image = Start;

                    trigger OnAction()
                    begin
                        Rec.RunWizard();
                        CurrPage.Update(false);
                    end;
                }
                action(EditWithWizard)
                {
                    Caption = 'Edit Step by Step', Comment = 'ESP="Editar paso a paso"';
                    ToolTip = 'Change this wizard step by step.', Comment = 'ESP="Modifica este asistente paso a paso."';
                    Image = Edit;

                    trigger OnAction()
                    begin
                        Rec.EditWithWizard();
                        CurrPage.Update(false);
                    end;
                }
            }
            group(AI)
            {
                Caption = 'AI and Files', Comment = 'ESP="IA y ficheros"';

                action(ExportRoute)
                {
                    Caption = 'Export', Comment = 'ESP="Exportar"';
                    ToolTip = 'Download this wizard as a JSON file to import it in another environment.', Comment = 'ESP="Descarga este asistente como fichero JSON para importarlo en otro entorno."';
                    Image = Export;

                    trigger OnAction()
                    var
                        RouteExchange: Codeunit "WPT Route Exchange";
                    begin
                        RouteExchange.ExportRoute(Rec);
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

                actionref(EditWithWizard_Promoted; EditWithWizard)
                {
                }
            }
            group(Category_AI)
            {
                Caption = 'AI and Files', Comment = 'ESP="IA y ficheros"';

                actionref(ExportRoute_Promoted; ExportRoute)
                {
                }
            }
        }
    }
}
