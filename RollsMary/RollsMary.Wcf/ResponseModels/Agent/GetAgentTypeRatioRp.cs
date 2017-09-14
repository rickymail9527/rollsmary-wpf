using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.AgentContext;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentTypeRatioRp : BaseListRp {

        [DataMember]
        public List<GetAgentTypeRatioResult> wLst { get; set; }
    }
}