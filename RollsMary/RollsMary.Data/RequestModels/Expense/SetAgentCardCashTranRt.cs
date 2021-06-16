using RollsMary.Data.DataContext.ExpenseContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Expense {

    [DataContract]
    public class SetAgentCardCashTranRt : BaseRt {

        [DataMember]
        public string pCardNo { get; set; }

        [DataMember]
        public List<GetAgentCardCashTran_ByRowIDResult> pAgentCardData { get; set; }
    }
}