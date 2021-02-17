using RollsMary.Data.DataContext.ExpenseContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Expense {

    [DataContract]
    public class GetAgentCardCreditTran_ByCardCodeInRp : BaseListRp {

        [DataMember]
        public GetAgentCardCreditTran_ByCardCodeInResult wResult { get; set; }
    }
}