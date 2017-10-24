using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class CRM_GetAgentAuthList_ByAgentCode_ShareRp : BaseListRp {
        [DataMember]
        public List<CRM_GetAgentAuthList_ByAgentCode_ShareResult> wLst { get; set; }
    }
}