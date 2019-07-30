
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    public class GetVIPRealTimeWorkRecordListRt : BaseListRt {
        [DataMember]
        public DateTime? pFromDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public long? pUsrRid { get; set; }

        [DataMember]
        public long? pTeamRid { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

    }
}
