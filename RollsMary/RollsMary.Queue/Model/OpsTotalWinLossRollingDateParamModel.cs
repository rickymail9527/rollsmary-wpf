using System;

namespace RollsMary.Queue.Model {
    /// <summary>
    /// 用于OP#20207 OPSMAN 營運總匯SMS 6/29  [spa].[SetProcessOpsTotalWinLossRollingByDateSMS]的@pXML 參數
    /// </summary>
    public class OpsTotalWinLossRollingDateParamModel {
        public DateTime? wThisDayStartDateTime { get; set; }
        public DateTime? wThisDayEndDateTime { get; set; }
        public DateTime? wThisMonthStartDateTime { get; set; }
        public DateTime? wThisMonthEndDateTime { get; set; }
        public string wType { get; set; }

        public string wOpsManSMSUrl { get; set; }

        public string wOpsManSMSToken { get; set; }

        public string wOpsManSMSGroupID { get; set; }
    }
}
