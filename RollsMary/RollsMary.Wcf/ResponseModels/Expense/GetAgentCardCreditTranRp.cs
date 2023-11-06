using RollsMary.Data.DataContext.ExpenseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Expense {

    [DataContract]
    public class GetAgentCardCreditTranRp : BaseListRp {

        [DataMember]
        public List<GetAgentCardCreditTranResult> mLst { get; set; }
    }
}