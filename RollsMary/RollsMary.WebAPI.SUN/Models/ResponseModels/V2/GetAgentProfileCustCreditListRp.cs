using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 10. Get Agent Profile Cust Credit List 獨立客人批額列表
    /// </summary>
    public class GetAgentProfileCustCreditListRp : ResponseBaseModel {
        private List<GetAgentProfileCustCreditListDataModel> _data = new List<GetAgentProfileCustCreditListDataModel>();
        [JsonProperty(PropertyName = "data")]
        public List<GetAgentProfileCustCreditListDataModel> Data { get { return _data; } set { _data = value; } }

    }

    public class GetAgentProfileCustCreditListDataModel {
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