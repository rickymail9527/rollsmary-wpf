using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetBookingGolfCourseRp : BaseRp {

        [DataMember]
        public List<GetBookingGolfCourseResult> wLst { get; set; }
    }
}
