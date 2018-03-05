using RollsMary.Data.DataContext.ExpenseContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Expense {

    [DataContract]
    public class GetAgentCardCashTran_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetAgentCardCashTran_ByRowIDResult wResult { get; set; }
    }
}