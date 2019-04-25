using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 12. Get Agent Profile Cust List  取得客人名單
    /// </summary>
    public class GetAgentProfileCustListRp : ResponseBaseModel {
        private List<GetAgentProfileCustListDataModel> _data = new List<GetAgentProfileCustListDataModel>();
        [JsonProperty(PropertyName = "data")]
        public List<GetAgentProfileCustListDataModel> Data { get { return _data; } set { _data = value; } }

    }

    public class GetAgentProfileCustListDataModel {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "customerRID")]
        public long CustomerRID { get; set; }

        [JsonProperty(PropertyName = "custName")]
        public string CustName { get; set; }
    }
}