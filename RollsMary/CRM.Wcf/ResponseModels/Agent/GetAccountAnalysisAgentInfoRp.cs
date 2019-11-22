using CRM.Data.DataContext.AgentDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAccountAnalysisAgentInfoRp : BaseListRp {
        [DataMember]
        public List<GetAccountAnalysisAgentInfoResult> wLst { get; set; }
    }
}