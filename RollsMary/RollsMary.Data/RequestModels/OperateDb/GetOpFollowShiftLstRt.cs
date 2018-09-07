using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOpFollowShiftLstRt : BaseListRt {
        [DataMember]
        public string pDutyLocation { get; set; }
        [DataMember]
        public string pDutySiteCode { get; set; }
        [DataMember]
        public DateTime? pDate { get; set; }
        [DataMember]
        public int? pShift { get; set; }
    }
}