using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    public class GetBookingPrivatePlaneLstRp : BaseListRp {
        [DataMember]
        public List<GetBookingPrivatePlaneLstResult> wLst { get; set; }
    }
}