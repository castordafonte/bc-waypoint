permissionset 88000 "WPT Waypoint"
{
    Caption = 'Waypoint Administrator', Comment = 'ESP="Administrador de Waypoint"';
    Assignable = true;

    Permissions =
        tabledata "WPT Route" = RIMD,
        tabledata "WPT Waypoint" = RIMD,
        tabledata "WPT Waypoint Field" = RIMD,
        table "WPT Route" = X,
        table "WPT Waypoint" = X,
        table "WPT Waypoint Field" = X,
        table "WPT Field Status Buffer" = X,
        codeunit "WPT Waypoint Mgt." = X,
        codeunit "WPT Guided Experience" = X,
        codeunit "WPT Route Exchange" = X,
        codeunit "WPT Object Catalog" = X,
        codeunit "WPT Notifications" = X,
        codeunit "WPT Wizard Completion" = X,
        page "WPT Route List" = X,
        page "WPT Route Card" = X,
        page "WPT Waypoint Subpage" = X,
        page "WPT Waypoint Field List" = X,
        page "WPT Waypoint Field Subpage" = X,
        page "WPT Text Editor" = X,
        page "WPT Wizard Runner" = X,
        page "WPT Field Status Part" = X,
        page "WPT Route Setup Wizard" = X,
        page "WPT Route Template" = X;
}
