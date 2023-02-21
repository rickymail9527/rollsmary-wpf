using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetCalendarInfoList_ByTripRidRp : BaseListRp {
        [DataMember]
        public List<GetCalendarInfoList_ByTripRidResult> wLst { get; set; }
    }
}