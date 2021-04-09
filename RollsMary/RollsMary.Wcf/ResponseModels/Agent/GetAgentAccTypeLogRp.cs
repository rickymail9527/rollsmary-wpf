using RollsMary.Data.DataContext.SUNERP.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentAccTypeLogRp : BaseListRp {

        [DataMember]
        public List<GetAgentAccTypeLogResult> wLst { get; set; }
    }
}