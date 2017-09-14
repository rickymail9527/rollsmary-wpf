using RollsMary.Data.DataContext.ExpenseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Expense {

    [DataContract]
    public class GetAgentCardApplicationRp : BaseListRp {

        [DataMember]
        public List<GetAgentCardApplicationResult> mLst { get; set; }
    }
}