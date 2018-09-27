using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class SetProcessOperateTranFollowMovementRt : BaseRt {

        [DataMember]
        public List<OpTranFollowMovement> pOpTranFollowMovementLst { get; set; }
        [DataMember]
        public List<OpTranFollowMovementDtl> pOpTranFollowMovementDtlLst { get; set; }
        [DataMember]
        public char pReturnResultSet { get; set; }
    }

    public class OpTranFollowMovement {
        public long? RowID { get; set; }
        public DateTime? wCurDateTime { get; set; }
        public string wStatus { get; set; }
        public string wDutyLocation { get; set; }
        public string wDutySiteCode { get; set; }
        public long? wOpFollowStaffRID { get; set; }
        public long? wOpFollowStaffRID_Org { get; set; }
        public long? wUpdBy { get; set; }
        public DateTime wUpdDt { get; set; }
        public char RecordState { get; set; }
    }

    public class OpTranFollowMovementDtl {
        public long? RowID { get; set; }
        public long? wOperateTranFollowMovementRid { get; set; }
        public long? wOperateTranFollowRid { get; set; }
        public DateTime? wCurDateTime { get; set; }
        public string wStatus { get; set; }
        public long? wUpdBy { get; set; }
        public DateTime wUpdDt { get; set; }
        public char RecordState { get; set; }
    }
}
