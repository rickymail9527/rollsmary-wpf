using RollsMary.Data.DataContext.ExpenseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Expense {

    [DataContract]
    public class GetCompCageListRp : BaseListRp {

        [DataMember]
        public List<GetCompCageListResult> mLst { get; set; }
    }
}