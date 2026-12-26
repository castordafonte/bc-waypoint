page 88003 "WPT Waypoint Field List"
{
    Caption = 'Waypoint Fields', Comment = 'ESP="Campos del paso"';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "WPT Waypoint Field";
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Fields)
            {
                field("Field No."; Rec."Field No.")
                {
                }
                field("Field Caption"; Rec."Field Caption")
                {
                }
                field(Check; Rec.Check)
                {
                }
                field(Suggestion; Rec.Suggestion)
                {
                }
                field("Default Value"; Rec."Default Value")
                {
                }
                field("Apply Default"; Rec."Apply Default")
                {
                }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Waypoint: Record "WPT Waypoint";
    begin
        // The Field No. lookup filters by Table ID, so it must be known before the line is inserted.
        Rec.FilterGroup(2);
        if (Rec.GetFilter("Route Code") <> '') and (Rec.GetFilter("Step No.") <> '') then
            if Waypoint.Get(Rec.GetRangeMin("Route Code"), Rec.GetRangeMin("Step No.")) then
                Rec."Table ID" := Waypoint."Table ID";
        Rec.FilterGroup(0);
    end;
}
