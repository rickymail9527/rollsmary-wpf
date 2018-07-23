using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetTripListRp : BaseListRp {
        [DataMember]
        public List<GetTripListResult> wLst { get; set; }
    }
}