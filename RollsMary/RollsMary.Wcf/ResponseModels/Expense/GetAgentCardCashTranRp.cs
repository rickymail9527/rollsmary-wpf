using RollsMary.Data.DataContext.ExpenseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Expense {

    [DataContract]
    public class GetAgentCardCashTranRp : BaseListRp {

        [DataMember]
        public List<GetAgentCardCashTranResult> mLst { get; set; }
    }
}