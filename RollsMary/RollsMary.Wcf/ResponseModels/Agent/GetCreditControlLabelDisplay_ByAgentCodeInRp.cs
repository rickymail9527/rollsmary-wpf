using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetCreditControlLabelDisplay_ByAgentCodeInRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlLabelDisplay_ByAgentCodeInResult> wLst { get; set; }
    }
}