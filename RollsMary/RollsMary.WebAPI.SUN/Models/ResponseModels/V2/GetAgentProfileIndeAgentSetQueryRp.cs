using Newtonsoft.Json;
using System.Collections.Generic;
namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 18.6.3 Get Agent Profile IndeAgentSet Query   下線獨立戶口設置 （下線戶口查詢） 
    /// </summary>
    public class GetAgentProfileIndeAgentSetQueryRp : ResponseBaseModel {
        private List<GetAgentProfileIndeAgentSetQueryDataModel> _data = new List<GetAgentProfileIndeAgentSetQueryDataModel>();
        [JsonProperty(PropertyName = "data")]
        public List<GetAgentProfileIndeAgentSetQueryDataModel> Data { get { return _data; } set { _data = value; } }
    }
    public class GetAgentProfileIndeAgentSetQueryDataModel {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCode")]
        public string AgentCode { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "profileTranType")]
        public string ProfileTranType { get; set; }

        [JsonProperty(PropertyName = "isDefaultSetting")]
        public string IsDefaultSetting { get; set; }
    }
}