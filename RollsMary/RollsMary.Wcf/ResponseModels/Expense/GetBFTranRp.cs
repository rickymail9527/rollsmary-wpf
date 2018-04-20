using RollsMary.Data.DataContext.ExpenseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Expense {

    [DataContract]
    public class GetBFTranRp : BaseListRp {

        [DataMember]
        public List<GetBFTranResult> mLst { get; set; }
    }
}