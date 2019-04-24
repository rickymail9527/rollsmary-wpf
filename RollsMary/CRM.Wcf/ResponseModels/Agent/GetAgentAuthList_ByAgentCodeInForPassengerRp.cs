using CRM.Data.DataContext.AgentDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentAuthList_ByAgentCodeInForPassengerRp : BaseListRp {
        [DataMember]
        public List<GetAgentAuthList_ByAgentCodeInForPassenger_AgentResult> wLst { get; set; }
    }
}