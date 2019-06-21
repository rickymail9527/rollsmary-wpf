using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetTripDtlRp : BaseListRp {
        [DataMember]
        public List<GetTripDtlResult> wLst { get; set; }
    }
}