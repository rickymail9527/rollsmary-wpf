using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetCheckInServiceRt : BaseListRt {
        [DataMember]
        public List<SetCheckInServiceResult> pLst { get; set; }
    }
}
