using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingPickUpByTravelPkgRidRp : BaseRp {
        [DataMember]
        public List<GetBookingPickUpByTravelPkgRidResult> wLst { get; set; }
    }

}