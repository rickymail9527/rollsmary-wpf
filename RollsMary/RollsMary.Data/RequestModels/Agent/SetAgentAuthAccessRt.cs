using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class SetAgentAuthAccessRt : BaseListRt {
        [DataMember]
        public List<GetAgentAuthAccessLstResult> pData { get; set; }
    }
}
