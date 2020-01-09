using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingPrivatePlaneByBookingRidRp : BaseRp {
        [DataMember]
        public List<GetBookingPrivatePlaneByBookingRidResult> wLst { get; set; }
    }
}