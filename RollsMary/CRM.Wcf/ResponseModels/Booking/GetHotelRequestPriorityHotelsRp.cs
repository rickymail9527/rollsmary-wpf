using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetHotelRequestPriorityHotelsRp : BaseRp {
        [DataMember]
        public List<GetHotelRequestPriorityHotelsResult> wLst { get; set; }
    }
}