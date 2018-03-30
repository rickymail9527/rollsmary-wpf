using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetDeptReqRoomHotelDailyLstRp : BaseRp {
        [DataMember]
        public List<GetDeptReqRoomHotelDailyLstResult> wLst { get; set; }
    }
}