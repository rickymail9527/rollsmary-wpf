using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetTicketRt : BaseListRt {

        [DataMember]
        public List<SetTicketResult> pLst { get; set; }

    }
}
