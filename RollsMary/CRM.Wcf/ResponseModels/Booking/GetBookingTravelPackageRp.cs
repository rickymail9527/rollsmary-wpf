using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingTravelPackageRp: BaseListRp {
        [DataMember]
        public List<GetBookingTravelPackageResult> wLst { get; set; }
    }
}