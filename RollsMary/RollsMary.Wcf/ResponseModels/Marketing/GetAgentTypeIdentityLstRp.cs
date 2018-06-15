using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetAgentTypeIdentityLstRp : BaseListRp {
        [DataMember]
        public List<GetAgentTypeIdentityLstResult> wLst { get; set; }
    }
}