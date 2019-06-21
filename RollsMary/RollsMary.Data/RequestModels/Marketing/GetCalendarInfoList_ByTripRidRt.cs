using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetCalendarInfoList_ByTripRidRt : BaseListRt {
        [DataMember]
        public long pTripRid { get; set; }

        [DataMember]
        public DateTime pFromDate { get; set; }

        [DataMember]
        public DateTime pToDate { get; set; }
    }
}
