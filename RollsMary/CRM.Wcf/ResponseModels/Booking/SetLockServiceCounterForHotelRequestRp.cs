using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SetLockServiceCounterForHotelRequestRp : BaseRp {
        [DataMember]
        public List<SetLockServiceCounterForHotelRequestResult> wLst { get; set; }
    }
}