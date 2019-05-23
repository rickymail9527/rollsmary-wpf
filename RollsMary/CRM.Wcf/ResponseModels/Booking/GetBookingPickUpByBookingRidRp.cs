using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingPickUpByBookingRidRp : BaseRp {
        [DataMember]
        public List<GetBookingPickUpByBookingRidResult> wLst { get; set; }
    }

}