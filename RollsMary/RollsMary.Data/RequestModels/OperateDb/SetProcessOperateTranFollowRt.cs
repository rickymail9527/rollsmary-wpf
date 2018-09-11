using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class SetProcessOperateTranFollowRt : BaseRt {

        [DataMember]
        public List<OperateTranFollow> pOperateTranFollowLst { get; set; }
        [DataMember]
        public char pReturnResultSet { get; set; }
    }

    public class OperateTranFollow {
        public long? RowID { get; set; }
        public long? wOperateTranRID { get; set; }
        public long? wOperateTranDtlRID { get; set; }
        public DateTime wCurDateTime { get; set; }
        public string wDutyLocation { get; set; }
        public string wDutySiteCode { get; set; }
        public string wStatus { get; set; }
        public long? wCurFollowStaffRid { get; set; }
        public string wAssignMode { get; set; }
        public char wHasNewOpTableHis { get; set; }
        public string wRejectReason { get; set; }
        public string wRemark { get; set; }
        public string RecordState { get; set; }
        public string wFollowAction { get; set; }
        public long? wDtlOpFollowStaffRID { get; set; }
        public string wDtlStatus { get; set; }
        public string wDtlRejectReason { get; set; }
        public long wUpdBy { get; set; }
        public DateTime wUpdDt { get; set; }
    }
}