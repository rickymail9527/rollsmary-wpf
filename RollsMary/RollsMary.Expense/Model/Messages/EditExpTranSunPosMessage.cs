using RollsMary.Share.Models;

namespace RollsMary.Expense.Model {
    public class EditExpTranSunPosMessage : ModelBase {
        public long RowId { get; set; }

        public char pActionType { get; set; }
    }
}
