using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetHotelRoomRequestSummaryRp : BaseListRp {
        [DataMember]
        public List<GetHotelRoomRequestSummaryResult> wLst { get; set; }
    }
}