using CRM.Data.DataContext.AgentDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAccountAnalysisRp : BaseListRp {
        [DataMember]
        public List<GetAccountAnalysisResult> wLst { get; set; }
    }
}