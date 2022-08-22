using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentContactLstRp : BaseListRp {

        [DataMember]
        public List<GetAgentContactLstResult> wLst { get; set; }
    }
}