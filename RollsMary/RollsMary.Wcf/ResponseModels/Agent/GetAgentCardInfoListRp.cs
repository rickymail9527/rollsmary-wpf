using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentCardInfoListRp : BaseListRp {

        [DataMember]
        public List<GetAgentCardInfoResult> wLst { get; set; }
    }
}