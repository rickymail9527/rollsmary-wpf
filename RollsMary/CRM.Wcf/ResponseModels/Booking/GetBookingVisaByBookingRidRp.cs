using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    public class GetBookingVisaByBookingRidRp : BaseRp {
        [DataMember]
        public List<GetBookingVisaByBookingRidResult> wLst { get; set; }
    }
}