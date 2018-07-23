using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    public class GetBookingFerryLstRp : BaseRp {
        [DataMember]
        public List<GetBookingFerryLstResult> wLst { get; set; }
    }
}