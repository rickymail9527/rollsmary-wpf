using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetAgentCredit_AgentCodeInRp : BaseListRp {

        [DataMember]
        public List<GetAgentCredit_AgentCodeInResult> wLst { get; set; }
    }
}