using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetBookingRoomByBookingRidRp : BaseRp {

        [DataMember]
        public List<GetBookingRoomByBookingRidResult> wLst { get; set; }
    }
}