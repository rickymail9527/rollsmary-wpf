using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class SetOpStaffLocationMovementRt : BaseRt {

        [DataMember]
        public List<OpStaffLocationMovement> pOpStaffLocationMovementLst { get; set; }
        [DataMember]
        public char pReturnResultSet { get; set; }
    }

    public class OpStaffLocationMovement {
        public long? RowID { get; set; }
        public long? wOpFollowStaffRID { get; set; }
        public DateTime? wCurDateTime { get; set; }
        public string wDutyLocation { get; set; }
        public string wDutySiteCode { get; set; }
        public string wDutyLocation_Org { get; set; }
        public string wDutySiteCode_Org { get; set; }
        public string wStatus { get; set; }
        public string wRejectReason { get; set; }
        public long? wUpdBy { get; set; }
        public DateTime wUpdDt { get; set; }
        public char RecordState { get; set; }
    }
}
