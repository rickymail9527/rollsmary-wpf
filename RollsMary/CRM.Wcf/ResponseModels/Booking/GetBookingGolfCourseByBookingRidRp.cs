using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingGolfCourseByBookingRidRp : BaseRp {
        [DataMember]
        public List<GetBookingGolfCourseByBookingRidResult> wLst { get; set; }
    }

}
