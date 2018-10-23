using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetPriceCostAndHandlingFeeRt : BaseRt {

        [DataMember]
        public long pRouteRid { get; set; }

        [DataMember]
        public DateTime pDepartureDate { get; set; }
    }
}
