using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetDeptRoomCalendarSummaryRt : BaseListRt {
        [DataMember]
        public string pDept { get; set; }
        [DataMember]
        public long pHotelRid { get; set; }
        [DataMember]
        public DateTime? pStartDate { get; set; }
        [DataMember]
        public DateTime? pEndDate { get; set; }
    }
}
