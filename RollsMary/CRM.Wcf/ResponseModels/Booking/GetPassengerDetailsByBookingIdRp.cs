using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    public class GetPassengerDetailsByBookingIdRp : BaseListRp {
        [DataMember]
        public List<GetPassengerDetailsByBookingId_BookingResult> wLst { get; set; }
    }
}