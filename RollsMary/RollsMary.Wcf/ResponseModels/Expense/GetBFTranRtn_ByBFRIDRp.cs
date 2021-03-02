using RollsMary.Data.DataContext.ExpenseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Expense {

    [DataContract]
    public class GetBFTranRtn_ByBFRIDRp : BaseListRp {

        [DataMember]
        public List<GetBFTranRtn_ByBFRIDResult> mLst { get; set; }
    }
}