using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 16. Get Auth Agent Tel List  授權人電話號碼
    /// </summary>
    public class GetAgentProfileTelListRp : ResponseBaseModel {
        private List<GetAgentProfileTelListDataModel> _data = new List<GetAgentProfileTelListDataModel>();
        [JsonProperty(PropertyName = "data")]
        public List<GetAgentProfileTelListDataModel> Data { get { return _data; } set { _data = value; } }

    }

    public class GetAgentProfileTelListDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "authAgentCodeIn")]
        public string AuthAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "usrSMSTelRID")]
        public long UsrSMSTelRID { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }
        [JsonProperty(PropertyName = "authCName")]
        public string AuthCName { get; set; }

    }
}