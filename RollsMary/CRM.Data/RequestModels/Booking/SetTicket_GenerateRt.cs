using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetTicket_GenerateRt : BaseListRt {

        [DataMember]
        public List<SetTicket_GenerateResult> pLst { get; set; }

    }
}
