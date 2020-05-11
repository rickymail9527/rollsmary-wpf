using Newtonsoft.Json;
using System.Collections.Generic;
namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    ///18.11 Get AgentList By UpLvlAgentCodeIn 取得下線戶口List
    /// </summary>
    public class GetAgentListByUpLvlAgentCodeInRp : ResponseBaseModel {
        private List<GetAgentListByUpLvlAgentCodeInDataModel> _data = new List<GetAgentListByUpLvlAgentCodeInDataModel>();
        [JsonProperty(PropertyName = "data")]
        public List<GetAgentListByUpLvlAgentCodeInDataModel> Data { get { return _data; } set { _data = value; } }
    }
    public class GetAgentListByUpLvlAgentCodeInDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { set; get; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string AgentCodeDisplay { set; get; }

        [JsonProperty(PropertyName = "agentCode")]
        public string AgentCode { set; get; }

        [JsonProperty(PropertyName = "agentCode_Old")]
        public string AgentCode_Old { set; get; }

        [JsonProperty(PropertyName = "agentCode_Src")]
        public string AgentCode_Src { set; get; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentCName { set; get; }

    }
}