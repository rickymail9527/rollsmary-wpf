using System.ComponentModel;
using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Expense.Model {
    public class EditExpTranMessage : MessageBase {

        public long RowId { get; set; }

    }
}
