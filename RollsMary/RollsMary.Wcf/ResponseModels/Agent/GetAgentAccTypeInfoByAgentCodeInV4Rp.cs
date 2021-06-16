using RollsMary.Data.DataContext.SUNERP.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentAccTypeInfoByAgentCodeInV4Rp : BaseListRp {

        [DataMember]
        public List<GetAgentAccTypeInfoByAgentCodeInV4Result> wLst { get; set; }
    }
}