codeunit 88005 "WPT Wizard Completion"
{
    Access = Internal;
    Permissions = tabledata "WPT Route" = m;

    procedure Complete(RouteCode: Code[20])
    var
        Route: Record "WPT Route";
    begin
        Route.Get(RouteCode);
        Route.MarkCompleted();
    end;
}
