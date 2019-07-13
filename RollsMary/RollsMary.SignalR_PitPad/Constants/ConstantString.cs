namespace RollsMary.SignalR_PitPad.Constants {
    public class ConstantString {
        public const string PRECONDITION_STR =
@"
SET ANSI_NULLS ON 
SET ANSI_PADDING ON 
SET ANSI_WARNINGS ON 
SET CONCAT_NULL_YIELDS_NULL ON 
SET QUOTED_IDENTIFIER ON 
SET NUMERIC_ROUNDABORT OFF 
SET ARITHABORT ON
";
        public const string CONDITION_ROW_ID_STR = @" WHERE m.RowID > ";
        public const string CONDITION_UPDATE_DATE_STR = @" WHERE m.wUpdDt > ";
        public const string SUNERPCONDITION_UPDATE_DATE_STR = @" WHERE m.UpdDT > ";
    }
}
