using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.AgentContext;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentTypeRatioV2Rp : BaseListRp {

        [DataMember]
        public List<GetAgentTypeRatioV2Result> wLst { get; set; }
    }
}