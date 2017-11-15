using CRM.Data.DataContext.AgentDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAccountRelationshipAnalysisLstRp : BaseListRp {
        [DataMember]
        public List<GetAccountRelationshipAnalysisLstResult> wLst { get; set; }
    }
}