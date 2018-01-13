using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetRoomRequestSummaryLstRt : BaseListRt {
        [DataMember]
        public string pDeptCode { get; set; }

        [DataMember]
        public DateTime? pDate { get; set; }

        [DataMember]
        public long? pHotelRid { get; set; }
    }
}
