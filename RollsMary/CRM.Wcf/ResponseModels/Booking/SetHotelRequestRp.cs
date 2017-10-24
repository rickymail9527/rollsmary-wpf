using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SetHotelRequestRp : BaseListRp {
        [DataMember]
        public List<SetHotelRequestResult> wLst { get; set; }
    }
}