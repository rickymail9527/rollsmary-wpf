using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 13. Set Agent Profile Cust Credit  獨立客人批額
    /// </summary>
    public class SetAgentProfileCustCreditRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "locationGrp")]
        public string LocationGrp { get; set; }

        [JsonProperty(PropertyName = "customerRID")]
        public long CustomerRID { get; set; }

        [JsonProperty(PropertyName = "custCreditAmount")]
        public decimal CustCreditAmount { get; set; }

        [JsonProperty(PropertyName = "expiryDate")]
        public DateTime ExpiryDate { get; set; }

        [JsonProperty(PropertyName = "isDelete")]
        public char IsDelete { get; set; }
    }
}