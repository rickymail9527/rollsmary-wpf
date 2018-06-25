using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetRoomAllotmentDailyRecordRt : BaseListRt {

        [DataMember]
        public long? pHotelRid { get; set; }

        [DataMember]
        public DateTime? pFromDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public long? pRoomRid { get; set; }

        [DataMember]
        public long? pAllotmentGroupRid { get; set; }

        [DataMember]
        public long? pServiceCounterRid { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public string pFromDt { get; set; }

        [DataMember]
        public string pToDt { get; set; }
    }
}