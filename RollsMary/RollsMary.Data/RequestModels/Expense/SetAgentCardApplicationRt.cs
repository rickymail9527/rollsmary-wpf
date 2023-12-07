using RollsMary.Data.DataContext.ExpenseContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Expense {

    [DataContract]
    public class SetAgentCardApplicationRt : BaseRt {

        [DataMember]
        public List<GetAgentCardApplication_ByRowIDResult> pAgentCardApplicationData { get; set; }

        [DataMember]
        public bool pSetCredit { get; set; }
    }
}