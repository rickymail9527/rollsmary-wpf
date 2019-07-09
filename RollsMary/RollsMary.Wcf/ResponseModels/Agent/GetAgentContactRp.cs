using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentContactRp : BaseListRp {

        [DataMember]
        public List<GetAgentContactResult> wLst { get; set; }
    }
}