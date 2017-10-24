using System;

namespace RollsMary.Web.Models {

    public class ApiVwCustWinLossTranDisplay : ApiCustWinLossTran {
        public long? wRollTranImportRid { get; set; }
        public long? wCustomerImportRid { get; set; }
        public string wAgentCodeIn { get;set; }
        public string wAgentStaffName { get; set; }
        public string wPeriodCodeIn { get; set; }
        public string wShift { get; set; }
    }

    public class ApiCustWinLossTran : ApiBaseAgent {
        public string wRollTranNo { get; set; }
        public DateTime wDate { get; set; }
        public string wCustName { get; set; }
        public string wCapitalRemark { get; set; }
        public string wLeaveRemark { get; set; }
        public string wCustRemark { get; set; }
        public string wLikeRemark { get; set; }
        public DateTime? wStartTime { get; set; }
        public DateTime? wEndTime { get; set; }
        public decimal? wWinLoss { get; set; }
        public string wTableCodeIn { get; set; }
        public DateTime? wRealStartTime { get; set; }
        public DateTime? wRealEndTime { get; set; }
        public string wStatus { get; set; }
        public string wRemark { get; set; }
        public long? wUpdBy { get; set; }
        public DateTime? wUpdDt { get; set; }
        public decimal? wCapitalAmt { get; set; }
        public long? wCustomerRid { get; set; }
        public decimal? wRollingAmt { get; set; }
        public string wBatchNo { get; set; }
        public string wCurrCode { get; set; }
        public decimal? wFxRate { get; set; }
        public string wOperateType { get; set; }
        public long? wImportCustRid { get; set; }
        public string wImportCustName { get; set; }
    }
}
