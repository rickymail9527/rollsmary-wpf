using RollsMary.Data.DataContext.ExpenseContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Expense {

    [DataContract]
    public class GetAgentCardApplication_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetAgentCardApplication_ByRowIDResult wResult { get; set; }
    }
}