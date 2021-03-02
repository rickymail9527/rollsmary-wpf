using System.ComponentModel;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Share.Models;

namespace RollsMary.Expense.Model {
    public class EditExpTranCardMessage : ModelBase {

        public long RowId { get; set; }

        public char pActionType { get; set; }
    }
}
