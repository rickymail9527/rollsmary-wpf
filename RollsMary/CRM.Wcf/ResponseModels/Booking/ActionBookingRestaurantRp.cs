using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionBookingRestaurantRp : BaseRp {
        [DataMember]
        public List<ActionBookingRestaurantResult> wLst { get; set; }

        [DataMember]
        public long? wBookingRId { get; set; }

        [DataMember]
        public long? wBookingRestaurantId { get; set; }

        [DataMember]
        public string wRefNo { get; set; }
    }
}