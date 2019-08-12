using System.ComponentModel;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Share.Models;
using RollsMary.Expense.ExpenseService;

namespace RollsMary.Expense.Model {
    public class ExpTranOtherMessage : ModelBase {

        public long RowId { get; set; }
		public string pDataType { get; set; }
		public GetBFTran_ByRowIDResult pData { get; set; }

	}
}
