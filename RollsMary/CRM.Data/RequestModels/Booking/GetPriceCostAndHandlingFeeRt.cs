using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetPriceCostAndHandlingFeeRt : BaseListRt {

        [DataMember]
        public long pRouteRid { get; set; }
        [DataMember]
        public DateTime pDepartureDate { get; set; }
    }
}
