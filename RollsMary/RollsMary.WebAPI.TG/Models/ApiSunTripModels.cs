using Newtonsoft.Json;
using RollsMary.WebAPI.TG.DataContext;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.TG.Models {

    #region Request Models 
    public class GetPointBalanceRt {
        [JsonProperty(PropertyName = "wAgentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "Currency")]
        public string pCurrCode { get; set; }
    }

    public class GetAgentBalRt {
        [JsonProperty(PropertyName = "AgentId")]
        public string pAgentCodeIn { get; set; }
    }

    public class GetAuthPermissionRt {
        [JsonProperty(PropertyName = "AgentCodeIn")]
        public string pAgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "AgentCodeInAuth")]
        public string pAgentCodeInAuth { get; set; }
        [JsonProperty(PropertyName = "Tel_Code")]
        public string pDialCode { get; set; }
        [JsonProperty(PropertyName = "Tel")]
        public string pTel { get; set; }
    }

    public class GetAuthAccessRt {
        [JsonProperty(PropertyName = "AgentCodeIn")]
        public string pAgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "AgentCodeInAuth")]
        public string pAgentCodeInAuth { get; set; }
        [JsonProperty(PropertyName = "Tel_Code")]
        public string pDialCode { get; set; }
        [JsonProperty(PropertyName = "Tel")]
        public string pTel { get; set; }
    }

    public class GetAgentCommissionRt {
        [JsonProperty(PropertyName = "AgentCodeIn")]
        public string pAgentCodeIn { get; set; }
    }
    #endregion

    #region Response Models 

    public class GetPointBalanceRp : SunTripApiResponseBase {
        [JsonProperty(PropertyName = "Points")]
        public string wPoint { get; set; }
    }

    public class GetAuthPermissionRp : SunTripApiResponseBase {
        public List<SUNTrip_GetAuthPermissionResult> wLst { get; set; }


    }

    public class GetAgentBalRp : SunTripApiResponseBase {
        [JsonProperty(PropertyName = "Amount")]
        public decimal wAmount { get; set; }
    }

    public class GetAuthAccessRp : SunTripApiResponseBase {
        [JsonProperty(PropertyName = "wExpireDate")]
        public DateTime? wExpireDate { get; set; }
        [JsonProperty(PropertyName = "wLst")]
        public List<SUNTrip_GetAuthAccessResult> wLst { get; set; }


    }

    public class GetAgentCommissionRp : SunTripApiResponseBase {
        [JsonProperty(PropertyName = "Amount")]
        public decimal wAmount { get; set; }


    }
    #endregion

    #region Data Models
    public class SunTripApiResponseBase {
        [JsonProperty(PropertyName = "wMsgNo")]
        public int wCode { get; set; }

        [JsonProperty(PropertyName = "wSuccess")]
        public bool wSuccess { get; set; }

        [JsonProperty(PropertyName = "wMsg")]
        public string wMessage { get; set; }

        [JsonProperty(PropertyName = "wDatetime")]
        public DateTime wDatetime { get; set; }
    }
    #endregion
}