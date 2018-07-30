
using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class SetKPITeamTargetRp : BaseListRp {
        [DataMember]
        public List<SetKPITeamTargetResult> wResult { get; set; }
    }
}