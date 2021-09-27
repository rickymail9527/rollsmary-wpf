using CRM.Data.DataContext.AgentDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAccountAnalysisAgentRollingRp : BaseListRp {
        [DataMember]
        public List<GetAccountAnalysisAgentRollingResult> wLst { get; set; }
    }
}