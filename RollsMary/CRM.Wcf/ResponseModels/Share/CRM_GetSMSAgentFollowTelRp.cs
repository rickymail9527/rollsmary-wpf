using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class CRM_GetSMSAgentFollowTelRp : BaseListRp {
        [DataMember]
        public List<CRM_GetSMSAgentFollowTelResult> wLst { get; set; }
    }
}