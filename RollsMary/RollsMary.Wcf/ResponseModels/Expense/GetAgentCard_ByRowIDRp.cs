using RollsMary.Data.DataContext.ExpenseContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Expense {

    [DataContract]
    public class GetAgentCard_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetAgentCard_ByRowIDResult wResult { get; set; }
    }
}