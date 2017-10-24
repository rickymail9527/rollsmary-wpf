using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetHotelBookingRequestRp : BaseListRp {
        [DataMember]
        public List<GetHotelBookingRequestResult> wLst { get; set; }

    }
}