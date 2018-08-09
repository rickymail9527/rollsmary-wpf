using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class SetAgentMDRt : BaseListRt {
        [DataMember]
        public List<GetAgentMDResult> pData { get; set; }
    }
}
