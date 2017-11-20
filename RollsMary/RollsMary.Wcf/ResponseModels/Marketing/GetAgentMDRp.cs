using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetAgentMDRp : BaseListRp {
        [DataMember]
        public List<GetAgentMDResult> wLst { get; set; }
    }
}