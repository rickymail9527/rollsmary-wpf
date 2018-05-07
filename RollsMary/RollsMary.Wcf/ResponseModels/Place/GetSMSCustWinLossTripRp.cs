using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetSMSCustWinLossTripRp : BaseListRp {
        [DataMember]
        public List<GetSMSCustWinLossTripResult> wLst { get; set; }
        [DataMember]
        public long? wTripRid { get; set; }
    }
}