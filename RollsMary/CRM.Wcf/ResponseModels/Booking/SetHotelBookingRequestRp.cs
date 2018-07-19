using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SetHotelBookingRequestRp : BaseRp {
        [DataMember]
        public List<SetHotelBookingRequestResult> wLst { get; set; }
    }
}