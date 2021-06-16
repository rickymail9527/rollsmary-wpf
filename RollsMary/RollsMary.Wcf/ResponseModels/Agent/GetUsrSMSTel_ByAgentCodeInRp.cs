using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetUsrSMSTel_ByAgentCodeInRp : BaseListRp {

        [DataMember]
        public List<GetUsrSMSTel_ByAgentCodeInResult> wLst { get; set; }
    }
}