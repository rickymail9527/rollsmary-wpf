using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    public class GetPassengerByBookingRidRp : BaseRp {
        [DataMember]
        public List<GetPassengerByBookingRidResult> wLst { get; set; }
    }
}