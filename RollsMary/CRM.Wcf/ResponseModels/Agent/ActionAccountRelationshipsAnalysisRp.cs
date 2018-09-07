using CRM.Data.DataContext.AgentDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Agent {
    [DataContract]
    public class ActionAccountRelationshipsAnalysisRp : BaseRp {
        [DataMember]
        public List<ActionAccountRelationshipsAnalysisResult> wLst { get; set; }
    }
}