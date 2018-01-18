using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetTransportRt : BaseListRt {

        [DataMember]
        public List<SetTransportResult> pLst { get; set; }

    }
}
