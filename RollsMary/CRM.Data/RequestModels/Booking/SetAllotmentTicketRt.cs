using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetAllotmentTicketRt : BaseListRt {
        [DataMember]
        public List<SetAllotmentTicketResult> pLst { get; set; }

    }
}