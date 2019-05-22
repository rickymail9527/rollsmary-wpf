using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    public class GetBookingCheckInServiceByBookingRidRp : BaseRp {
        [DataMember]
        public List<GetBookingCheckInServiceByBookingRidResult> wLst { get; set; }
    }
}