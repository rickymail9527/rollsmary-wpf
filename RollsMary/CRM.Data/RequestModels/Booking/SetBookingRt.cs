using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetBookingRt : BaseListRt {
        [DataMember]
        public List<SetBookingResult> pLst { get; set; }

    }
}