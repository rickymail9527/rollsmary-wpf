
using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentTypeImportListRp : BaseListRp {
        [DataMember]
        public List<GetAgentTypeImportListResult> wLst { get; set; }
    }
}