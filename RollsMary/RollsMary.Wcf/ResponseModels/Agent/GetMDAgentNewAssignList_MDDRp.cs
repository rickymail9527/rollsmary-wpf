using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetMDAgentNewAssignList_MDDRp : BaseListRp {

        [DataMember]
        public List<GetMDAgentNewAssignList_MDDResult> wLst { get; set; }
    }
}