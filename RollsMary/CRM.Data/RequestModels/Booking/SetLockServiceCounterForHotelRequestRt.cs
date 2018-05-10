using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetLockServiceCounterForHotelRequestRt : BaseListRt {
        [DataMember]
        public List<SetLockServiceCounterForHotelRequestResult> pLst { get; set; }
    }
}