using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingFerryByTravelPkgRidRp : BaseListRp {
        [DataMember]
        public List<GetBookingFerryByTravelPkgRidResult> wLst { get; set; }
    }
}