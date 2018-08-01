using RollsMary.Data.DataContext.ExpenseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Expense {

    [DataContract]
    public class GetAgentCardRp : BaseListRp {

        [DataMember]
        public List<GetAgentCardResult> mLst { get; set; }
    }
}