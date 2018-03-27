using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetRoomAllotmentDailyRecordRt : BaseListRt {

        [DataMember]
        public long? pwHotelRid { get; set; }

        [DataMember]
        public DateTime? pwFromDate { get; set; }

        [DataMember]
        public DateTime? pwToDate { get; set; }

        [DataMember]
        public long? pwRoomRid { get; set; }

        [DataMember]
        public long? pwAllotmentGroupRid { get; set; }

        [DataMember]
        public long? pwServiceCounterRid { get; set; }

        [DataMember]
        public char? pwStatus { get; set; }
        [DataMember]
        public string pwFromDt { get; set; }
        [DataMember]
        public string pwToDt { get; set; }
    }
}