using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V4{
    // 2023-12-14 Osborn add, 開 BM 新戶
    public class NewTelebetBMCustomerRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "custCName")]
        public string pCustCName { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "telbNotifyAgent")]
        public string pTelbNotifyAgent { get; set; }

        [JsonProperty(PropertyName = "telbCreditType")]
        public string pTelbCreditType { get; set; }

        [JsonProperty(PropertyName = "platform")]
        public string pPlatform { get; set; }

        [JsonProperty(PropertyName = "ratio")]
        public int pRatio { get; set; }

        [JsonProperty(PropertyName = "isTelbPremiumAcc")]
        public char pIsTelbPremiumAcc { get; set; }

        [JsonProperty(PropertyName = "upLvlCustomerRid")]
        public long pUpLvlCustomerRid { get; set; }

        [JsonProperty(PropertyName = "custRemark")]
        public string pCustRemark { get; set; }

        [JsonProperty(PropertyName = "specificPW")]
        public string pSpecificPW { get; set; }
    }
}
