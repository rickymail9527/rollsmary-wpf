using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetAgentAuthTelByCodeInRp : BaseListRp {
        [DataMember]
        public List<GetAgentAuthTelByCodeInResult> wLst { get; set; }
    }
}