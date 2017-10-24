using CRM.Data.DataContext.AgentDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAccountRelationshipAnalysisRp : BaseListRp {
        [DataMember]
        public List<GetAccountRelationshipAnalysisResult> wLst { get; set; }
    }
}