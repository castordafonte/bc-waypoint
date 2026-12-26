permissionset 88001 "WPT Waypoint User"
{
    Caption = 'Waypoint User', Comment = 'ESP="Usuario de Waypoint"';
    Assignable = true;

    Permissions =
        tabledata "WPT Route" = Rm,
        tabledata "WPT Waypoint" = R,
        tabledata "WPT Waypoint Field" = R,
        table "WPT Route" = X,
        table "WPT Waypoint" = X,
        table "WPT Waypoint Field" = X,
        table "WPT Field Status Buffer" = X,
        codeunit "WPT Waypoint Mgt." = X,
        codeunit "WPT Guided Experience" = X,
        codeunit "WPT Route Exchange" = X,
        codeunit "WPT Notifications" = X,
        codeunit "WPT Wizard Completion" = X,
        page "WPT Route List" = X,
        page "WPT Wizard Runner" = X,
        page "WPT Field Status Part" = X;
}
