using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    public class GetCheckInPassengerDetailListRp : BaseListRp {
        [DataMember]
        public List<GetCheckInPassengerDetailListResult> wLst { get; set; }
    }
}