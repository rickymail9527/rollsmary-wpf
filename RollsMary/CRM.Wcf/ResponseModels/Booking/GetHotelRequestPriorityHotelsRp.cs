using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetHotelRequestPriorityHotelsRp : BaseListRp {
        [DataMember]
        public List<GetHotelRequestPriorityHotelsResult> wLst { get; set; }
    }
}