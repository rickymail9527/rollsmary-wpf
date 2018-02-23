using RollsMary.Data.DataContext.ExpenseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Expense {

    [DataContract]
    public class GetExpenseManagementRp : BaseListRp {

        [DataMember]
        public List<GetExpenseManagementResult> mLst { get; set; }
    }
}