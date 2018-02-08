using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
  public  class SetProcessTripRt:BaseListRt {
        [DataMember]
        public List<GetTrip_ByRowIDResult> pTripData { get; set; }
        [DataMember]
        public List<GetTripDtlLst_ByTripRidResult> pTripDtlListData { get; set; }
    }
}
