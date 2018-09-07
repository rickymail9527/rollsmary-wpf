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
        public long RowID { get; set; }
        public string wOperateTranRID { get; set; }
        public string wOperateTranDtlRID { get; set; }
        public DateTime wCurDateTime { get; set; }
        public string wDutyLocation { get; set; }
        public string wDutySiteCode { get; set; }
        public string wStatus { get; set; }
        public string wCurFollowStaffRid { get; set; }
        public string wAssignMode { get; set; }
        public string RecordState { get; set; }
        public string wUpdBy { get; set; }
        public DateTime wUpdDt { get; set; }
    }
}