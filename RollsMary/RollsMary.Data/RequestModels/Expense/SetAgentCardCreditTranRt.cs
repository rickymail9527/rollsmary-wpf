using RollsMary.Data.DataContext.ExpenseContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Expense {

    [DataContract]
    public class SetAgentCardCreditTranRt : BaseRt {

        [DataMember]
        public List<GetAgentCardCreditTran_ByCardCodeInResult> pAgentCardData { get; set; }
    }
}