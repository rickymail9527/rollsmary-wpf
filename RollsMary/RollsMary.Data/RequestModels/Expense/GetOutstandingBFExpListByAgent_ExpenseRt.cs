using RollsMary.Data.DataContext.ExpenseContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Expense {

    [DataContract]
    public class GetOutstandingBFExpListByAgent_ExpenseRt : BaseRt {

		[DataMember]
		public string pAgentCodeIn { get; set; }

		[DataMember]
		public string pYearMth { get; set; }
	}
}