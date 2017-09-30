using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {

    [DataContract]
    public class GetAgentAuthList_AgentCode_ShareRp : BaseListRp {

        [DataMember]
        public List<GetAgentAuthList_ByAgentCodeInResult> wLst { get; set; }
    }
}