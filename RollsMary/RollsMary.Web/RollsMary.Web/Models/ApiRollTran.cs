using System;

namespace RollsMary.Web.Models {
    /// <summary>
    /// Rollex To Rollex Api Class -4.Roll(eRollTran)
    /// SELECT * FROM eRollTran WHERE  wTranNo= eRollTranDtl.wTranNo
    /// </summary>
    public class ApiRollTran : ApiBaseAgent {

        public string wTranNo { get; set; }
        public DateTime wDate { get; set; }
        public string wShift { get; set; }
        public DateTime? wInDateTime { get; set; }
        public DateTime? wOutDateTime { get; set; }
        public string wCounter { get; set; }
        public string wRollCount { get; set; }
        public string wChipCode { get; set; }
        public string wCurrCode { get; set; }
        public string wCardCode { get; set; }
        public decimal wRolling { get; set; }
        public decimal? wRollingKey { get; set; }
        public decimal wCustWinLoss { get; set; }
        public string wStatus { get; set; }
        public string wStatus_Place { get; set; }
        public string wStatus_SMS { get; set; }
        public string wPeriodCodeIn { get; set; }
        public long? wUpdBy { get; set; }
        public DateTime? wUpdDt { get; set; }
        public string wAgentStaffName { get; set; }
        public string wSettleInstantTranNo { get; set; }
        public string wIsOperateTran { get; set; }
        public string wIsGrpFirst { get; set; }
        public string wIsCageFirst { get; set; }
        public decimal wFxRate { get; set; }
        public string wIsPotentialAgent { get; set; }
        public long? wPotentialFollowUpBy { get; set; }
        public DateTime? wPotentialFollowUpDt { get; set; }
    }
}
