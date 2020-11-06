using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.SCM.Models.RequestModels {
    /// <summary>
    /// OP#20671  電投/好E投實時下水監察訊息
    /// </summary>
    public class TelebetMonitoringSMSRt {
        /* 傳參數ParamIn
            gamingType : SCM / EASYBET
            conditionType : CAPTIMES / WINCOUNT / WINAMOUNT
            conditionAmt : 10
            sessionID : 111111
            custID : AA9999-0001
            startDateTime : 2018-07-20 03:24
            capitalAmt : 1000000
            winlossAmt : 25000000
            followUserID : 300197
            zoneCD : D
        */
        [JsonProperty(PropertyName = "gamingType")]
        public string wGamingType { get; set; }

        [JsonProperty(PropertyName = "zoneCD")]
        public string wZoneCD { get; set; }

        [JsonProperty(PropertyName = "condition")]
        public string wCondition { get; set; }

        [JsonProperty(PropertyName = "conditionType")]
        public string wConditionType { get; set; }

        [JsonProperty(PropertyName = "conditionAmt")]
        public decimal wConditionAmt { get; set; }

        [JsonProperty(PropertyName = "sessionID")]
        public string wSessionID { get; set; }

        [JsonProperty(PropertyName = "custID")]
        public string wCustID { get; set; }

        [JsonProperty(PropertyName = "startDateTime")]
        public DateTime wStartDateTime { get; set; }

        [JsonProperty(PropertyName = "capitalAmt")]
        public decimal wCapitalAmt { get; set; }

        [JsonProperty(PropertyName = "winlossAmt")]
        public decimal wWinLossAmt { get; set; }

        [JsonProperty(PropertyName = "followUserID")]
        public string wFollowUserID { get; set; }
    }
}