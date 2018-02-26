using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetDeptRoomRequestSummaryLstRt : BaseListRt {
        [DataMember]
        public string pDeptCd { get; set; }
        [DataMember]
        public string pRegionCd { get; set; }
        [DataMember]
        public string pHotelType { get; set; }
        [DataMember]
        public long? pHotelRid { get; set; }
        [DataMember]
        public DateTime? pDate { get; set; }
    }
}
