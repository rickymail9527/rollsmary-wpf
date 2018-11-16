using RollsMary.Data.DataContext.ExpenseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Expense {

    [DataContract]
    public class GetOutstandingBFExpListByAgent_ExpenseRp : BaseListRp {

        [DataMember]
        public List<GetOutstandingBFExpListByAgent_ExpenseResult> wLst { get; set; }
    }
}