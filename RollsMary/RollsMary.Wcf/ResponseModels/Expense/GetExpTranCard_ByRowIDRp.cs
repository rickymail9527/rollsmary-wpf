using RollsMary.Data.DataContext.ExpenseContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Expense {

    [DataContract]
    public class GetExpTranCard_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetExpTranCard_ByRowIDResult wLst { get; set; }
    }
}