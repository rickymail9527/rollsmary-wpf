using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetTripDtlLst_ByTripRidRp :BaseListRp{
        [DataMember]
        public List<GetTripDtlLst_ByTripRidResult> wLst { get; set; } 
    }
}