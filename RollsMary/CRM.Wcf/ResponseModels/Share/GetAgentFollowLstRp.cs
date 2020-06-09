using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetAgentFollowLstRp : BaseRp {
        [DataMember]
        public List<GetAgentFollowLstResult> wLst { get; set; }
    }
}