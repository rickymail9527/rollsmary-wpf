using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class SetAgentFollowInfoByDateRp : BaseRp {
        [DataMember]
        public List<SetAgentFollowInfoByDateResult> wResult { get; set; }
    }
}