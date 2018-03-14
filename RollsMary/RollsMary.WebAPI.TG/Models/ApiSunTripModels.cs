using Newtonsoft.Json;
using RollsMary.WebAPI.TG.DataContext;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.TG.Models {

    #region Request Models 
    public class SyncExpenseRt {
        [JsonProperty(PropertyName = "acsRowId")]
        public long acsRowId { get; set; }

        [JsonProperty(PropertyName = "dataSource")]
        public string dataSource { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int compNo { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string agentCodeIn { get; set; }

        [JsonProperty(PropertyName = "customerName")]
        public string customerName { get; set; }

        [JsonProperty(PropertyName = "debitDate")]
        public DateTime debitDate { get; set; }

        [JsonProperty(PropertyName = "expenseDatetime")]
        public DateTime expenseDatetime { get; set; }

        [JsonProperty(PropertyName = "type")]
        public EXP_TYPE type { get; set; }

        [JsonProperty(PropertyName = "unit")]
        public int unit { get; set; }

        [JsonProperty(PropertyName = "unitPrice")]
        public Decimal unitPrice { get; set; }

        [JsonProperty(PropertyName = "referenceNo")]
        public string referenceNo { get; set; }

        [JsonProperty(PropertyName = "debitAmount")]
        public Decimal debitAmount { get; set; }

        [JsonProperty(PropertyName = "expenseAmount")]
        public Decimal expenseAmount { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string remark { get; set; }

        [JsonProperty(PropertyName = "expCategory")]
        public EXP_CATEGORY expCategory { get; set; }
    }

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
    }
    #endregion

    #region Response Models 
    public class SyncExpenseRp : SunTripApiResponseBase {
        [JsonProperty(PropertyName = "wAcsRowId")]
        public long wAcsRowId { get; set; }

    }

    public class GetPointBalanceRp : SunTripApiResponseBase {
        [JsonProperty(PropertyName = "Points")]
        public decimal wPoint { get; set; }
    }

    public class GetAuthPermissionRp : SunTripApiResponseBase {
        [JsonProperty(PropertyName = "wLst")]
        public List<SUNTrip_GetAuthPermissionResult> wLst { get; set; }
    }

    public class GetAgentBalRp : SunTripApiResponseBase {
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


    public enum EXP_TYPE {
        LIMO,
        HOTEL,
        PLANE,
        HELICOPTER,
        PRIVATE_PLANE,
        SHOW,
        RESTAURANT,
        FERRY,
        YACHT,
        LEADING,
        PICKUP,
        TOUR_GUIDE,
        VISA
    }

    public enum EXP_CATEGORY {
        DINE,
        ENTERTAINMENT,
        OTHER,
        SHOPPING,
        STAY,
        TRAVEL,
    }
    #endregion
}