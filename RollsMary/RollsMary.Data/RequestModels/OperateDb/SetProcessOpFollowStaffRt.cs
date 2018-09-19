using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class SetProcessOpFollowStaffRt : BaseRt {

        [DataMember]
        public List<OpFollowStaff> pOpFollowStaffLst { get; set; }
        [DataMember]
        public char pReturnResultSet { get; set; }
    }

    public class OpFollowStaff {
        public long? RowID { get; set; }
        public long? wFollowBy { get; set; }
        public DateTime? wDate { get; set; }
        public int? wShift { get; set; }
        public DateTime? wStartDateTime { get; set; }
        public DateTime? wEndDateTime { get; set; }
        public string wStatus { get; set; }
        public string wDutyLocation { get; set; }
        public string wDutySiteCode { get; set; }
        public long? wUpdBy { get; set; }
        public DateTime wUpdDt { get; set; }
        public char RecordState { get; set; }
    }
}