using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetHotelBookingsByRequestRidRp : BaseListRp {
        [DataMember]
        public List<GetHotelBookingsByRequestRidResult> wLst { get; set; }
    }
}