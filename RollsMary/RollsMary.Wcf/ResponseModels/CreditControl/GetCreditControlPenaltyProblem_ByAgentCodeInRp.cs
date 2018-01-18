using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlPenaltyProblem_ByAgentCodeInRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlPenaltyProblem_ByAgentCodeInResult> wLst { get; set; }
    }
}