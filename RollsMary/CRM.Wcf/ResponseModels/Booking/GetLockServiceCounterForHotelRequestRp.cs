using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    public class GetLockServiceCounterForHotelRequestRp : BaseListRp {

        [DataMember]
        public List<GetLockServiceCounterForHotelRequestResult> wLst { get; set; }
    }
}