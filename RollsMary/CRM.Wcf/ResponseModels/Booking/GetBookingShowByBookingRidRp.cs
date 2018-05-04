using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingShowByBookingRidRp : BaseListRp {
        [DataMember]
        public List<GetBookingShowByBookingRidResult> wLst { get; set; }
    }
}