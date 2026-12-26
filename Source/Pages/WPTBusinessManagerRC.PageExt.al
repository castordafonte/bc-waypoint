pageextension 88000 "WPT Business Manager RC" extends "Business Manager Role Center"
{
    // A new CDX demo tenant opens on this Role Center, so Waypoint is one click away from the start.
    actions
    {
        addlast(Embedding)
        {
            action(WPTWaypointWizards)
            {
                ApplicationArea = All;
                Caption = 'Waypoint', Comment = 'ESP="Waypoint"';
                ToolTip = 'Open the Waypoint wizards: guided, step-by-step setup of any extension.', Comment = 'ESP="Abre los asistentes Waypoint: configuración guiada paso a paso de cualquier extensión."';
                RunObject = page "WPT Route List";
            }
        }
        addlast(Sections)
        {
            group(WPTWaypoint)
            {
                Caption = 'Waypoint', Comment = 'ESP="Waypoint"';
                ToolTip = 'Guide users through the setup pages of any extension, step by step.', Comment = 'ESP="Guíe a los usuarios por las páginas de configuración de cualquier extensión, paso a paso."';

                action(WPTRouteList)
                {
                    ApplicationArea = All;
                    Caption = 'Waypoint Wizards', Comment = 'ESP="Asistentes Waypoint"';
                    ToolTip = 'Open the list of Waypoint wizards to run, edit or create them.', Comment = 'ESP="Abre la lista de asistentes Waypoint para ejecutarlos, editarlos o crearlos."';
                    RunObject = page "WPT Route List";
                }
                action(WPTCreateWizard)
                {
                    AccessByPermission = tabledata "WPT Route" = I;
                    ApplicationArea = All;
                    Caption = 'Create a Waypoint Wizard', Comment = 'ESP="Crear un asistente Waypoint"';
                    ToolTip = 'Create a Waypoint wizard step by step for the extension you choose.', Comment = 'ESP="Cree un asistente Waypoint paso a paso para la extensión que elija."';
                    RunObject = page "WPT Route Setup Wizard";
                }
            }
        }
    }
}
