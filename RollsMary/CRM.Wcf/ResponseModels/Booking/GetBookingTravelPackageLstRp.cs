using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    public class GetBookingTravelPackageLstRp : BaseListRp {
        [DataMember]
        public List<GetBookingTravelPackageLstResult> wLst { get; set; }
    }
}