using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetTrip_ByRowIDRp: BaseListRp {
        [DataMember]
        public List<GetTrip_ByRowIDResult> wLst { get; set; }
    }
}