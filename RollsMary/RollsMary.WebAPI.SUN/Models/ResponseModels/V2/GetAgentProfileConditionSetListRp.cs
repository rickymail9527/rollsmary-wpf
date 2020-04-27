using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 18.6.1 Get Agent Profile ConditionSet List  下線獨立戶口設置 
    /// </summary>
    public class GetAgentProfileConditionSetListRp : ResponseBaseModel {
        private List<GetAgentProfileConditionSetListDataModel> _data = new List<GetAgentProfileConditionSetListDataModel>();
        [JsonProperty(PropertyName = "data")]
        public List<GetAgentProfileConditionSetListDataModel> Data { get { return _data; } set { _data = value; } }
    }
    public class GetAgentProfileConditionSetListDataModel {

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