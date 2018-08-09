using RollsMary.Data.DataContext.ExpenseContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Expense {

    [DataContract]
    public class SetAgentCardRt : BaseRt {

        [DataMember]
        public List<GetAgentCard_ByRowIDResult> pAgentCardData { get; set; }

        [DataMember]
        public bool pSetCredit { get; set; }
    }
}