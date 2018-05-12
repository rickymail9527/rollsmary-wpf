using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetAgentAuthList_ByAgentCodeInForPassenger_ShareRp : BaseListRp {
        [DataMember]
        public List<GetAgentAuthList_ByAgentCodeInForPassenger_ShareResult> wLst { get; set; }
    }
}