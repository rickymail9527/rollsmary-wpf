using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentCompanyStoreCardRp : BaseListRp {
        [DataMember]
        public List<GetAgentCompanyStoreCardResult> wLst { get; set; }
    }
}