using RollsMary.Data.DataContext.ExpenseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Expense {

    [DataContract]
    public class GetExpTranCardRp : BaseListRp {

        [DataMember]
        public List<GetExpTranCardResult> mLst { get; set; }
    }
}