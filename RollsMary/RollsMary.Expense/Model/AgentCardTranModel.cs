using System.ComponentModel;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Share.Models;

namespace RollsMary.Expense.Model {
    public class AgentCardTranModel : ModelBase {

        public string pCardCodeIn { get; set; }

        public long RowId { get; set; }

        public char pActionType { get; set; }
    }
}
