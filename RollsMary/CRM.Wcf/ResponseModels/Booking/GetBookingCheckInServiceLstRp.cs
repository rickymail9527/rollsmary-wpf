using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace CRM.Wcf.ResponseModels.Booking {
    public class GetBookingCheckInServiceLstRp : BaseRp {
        [DataMember]
        public List<GetBookingCheckInServiceLstResult> wLst { get; set; }
    }
}