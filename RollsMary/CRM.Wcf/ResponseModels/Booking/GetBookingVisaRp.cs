using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    public class GetBookingVisaRp : BaseRp {
        [DataMember]
        public List<GetBookingVisaResult> wLst { get; set; }
    }
}