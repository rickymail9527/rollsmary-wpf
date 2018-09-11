
using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentTypeImportDtlRp : BaseListRp {
        [DataMember]
        public List<GetAgentTypeImportDtlResult> wLst { get; set; }
    }
}