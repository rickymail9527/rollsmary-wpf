using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 11. Get Agent Profile Cust Credit  獨立客人批額
    /// </summary>
    public class GetAgentProfileCustCreditRp : ResponseBaseModel {
        private GetAgentProfileCustCreditDataModel _data = new GetAgentProfileCustCreditDataModel();
        [JsonProperty(PropertyName = "data")]
        public GetAgentProfileCustCreditDataModel Data { get { return _data; } set { _data = value; } }

    }

    public class GetAgentProfileCustCreditDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "locationGrp")]
        public string LocationGrp { get; set; }

        [JsonProperty(PropertyName = "customerRID")]
        public long CustomerRID { get; set; }

        [JsonProperty(PropertyName = "custName")]
        public string CustName { get; set; }

        [JsonProperty(PropertyName = "custCreditAmount")]
        public decimal CustCreditAmount { get; set; }

        [JsonProperty(PropertyName = "expiryDate")]
        public DateTime ExpiryDate { get; set; }

    }
}