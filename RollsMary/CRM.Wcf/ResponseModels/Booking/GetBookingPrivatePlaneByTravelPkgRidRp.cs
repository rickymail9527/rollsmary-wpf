using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingPrivatePlaneByTravelPkgRidRp : BaseRp {
        [DataMember]
        public List<GetBookingPrivatePlaneByTravelPkgRidResult> wLst { get; set; }
    }
}