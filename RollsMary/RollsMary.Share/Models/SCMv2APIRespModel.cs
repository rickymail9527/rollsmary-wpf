using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.Share.Models {
    public class SCMv2APIRespModel {
        public long? memberSessionId { get; set; }
        public int? memberUserCode { get; set; }
        public string memberSessionToken { get; set; }
        public int? errCd { get; set; }
        public string errMsg { get; set; }
        public decimal? agentTotCustCurTableBal_HKD { get; set; }
        public decimal? agentTotCustCurTableBal_CNY { get; set; }
        public decimal? agentTotCustCurTableBal_PHP { get; set; }
        public decimal? custCurTableBal { get; set; }

        public SCMv2APIRespModel() {
            memberSessionId = -1;
            memberUserCode = -1;
            memberSessionToken = "";
            errCd = -1;
            errMsg = "";
            agentTotCustCurTableBal_HKD = 0;
            agentTotCustCurTableBal_CNY = 0;
            agentTotCustCurTableBal_PHP = 0;
            custCurTableBal = 0;
        }


        public class SCMv2GetRollingModelList {
            [JsonProperty(PropertyName = "dataList")]
            public List<SCMv2GetRollingModel> _rollLst { get; set; }
        }


        public class SCMv2GetRollingModel {
            public long memberSessionID { get; set; }
            public string memberInternalRID { get; set; } = "";
            public string agentInternalRID { get; set; } = "";
            public string currCode { get; set; }
            public string chipCD { get; set; }
            public string zoneCD { get; set; }
            public Nullable<decimal> totOpenBalance { get; set; }
            public Nullable<decimal> totWinLoss { get; set; }
            public Nullable<decimal> totBet { get; set; }
            public Nullable<decimal> totTips { get; set; }
            public Nullable<decimal> totTableBalance { get; set; }
            public Nullable<decimal> totNRefPur { get; set; }
        }
    }
}
