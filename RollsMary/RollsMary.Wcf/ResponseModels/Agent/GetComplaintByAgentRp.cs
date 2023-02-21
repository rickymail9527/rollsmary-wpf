using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetComplaintByAgentRp : BaseListRp {

        [DataMember]
        public List<GetComplaintByAgentResult> wLst { get; set; }
    }
}