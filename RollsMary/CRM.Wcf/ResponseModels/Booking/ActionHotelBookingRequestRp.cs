using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class ActionHotelBookingRequestRp : BaseRp {
        [DataMember]
        public List<ActionHotelBookingRequestResult> wLst { get; set; }
    }
}