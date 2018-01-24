using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class ActionBookingHotelRp : BaseRp {
        [DataMember]
        public List<ActionBookingHotelResult> wLst { get; set; }

        [DataMember]
        public long? pHotelBookingRId { get; set; }
    }
}