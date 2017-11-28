using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingAirTicketRt : BaseListRt {
        [DataMember]
        public long? pBookingRid { get; set; }
        [DataMember]
        public long? pTravePkgRid { get; set; }
    }
}