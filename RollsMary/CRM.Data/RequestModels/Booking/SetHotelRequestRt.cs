using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetHotelRequestRt : BaseListRt {
        [DataMember]
        public List<SetHotelRequestResult> pLst { get; set; }

    }
}