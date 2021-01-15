using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class TelebetMonitoringSMSRt {
        /* 傳參數ParamIn
            gamingType : SCM / EASYBET
            conditionType : CAPTIMES / WINCOUNT / WINAMOUNT
            conditionAmt : 10
            admissionId : 111111
            custId : AA9999-0001
            startDateTime : 2018-07-20 03:24
            capitalAmt : 1000000
            winlossAmt : 25000000
            followUserId : 300197
            
        */
        [JsonProperty(PropertyName = "gamingType")]
        public string GamingType { get; set; }

        [JsonProperty(PropertyName = "conditionType")]
        public string ConditionType { get; set; }

        [JsonProperty(PropertyName = "conditionAmt")]
        public decimal ConditionAmt { get; set; }

        [JsonProperty(PropertyName = "admissionId")]
        public long AdmissionID { get; set; }

        [JsonProperty(PropertyName = "custId")]
        public string CustID { get; set; }

        [JsonProperty(PropertyName = "startDateTime")]
        public DateTime StartDateTime { get; set; }

        [JsonProperty(PropertyName = "capitalAmt")]
        public decimal CapitalAmt { get; set; }

        [JsonProperty(PropertyName = "winlossAmt")]
        public decimal WinLossAmt { get; set; }

        [JsonProperty(PropertyName = "followUserId")]
        public string FollowUserID { get; set; }
    }
}