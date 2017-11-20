using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetBookingVisaRt : BaseListRt {
        [DataMember]
        public List<SetBookingVisaResult> pLst { get; set; }
    }
}
