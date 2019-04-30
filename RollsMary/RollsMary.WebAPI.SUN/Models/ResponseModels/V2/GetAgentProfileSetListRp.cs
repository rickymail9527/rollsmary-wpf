using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 5. Get Agent Profile Set List 下線戶口設定列表
    /// </summary>
    public class GetAgentProfileSetListRp : ResponseBaseModel {
        private List<GetAgentProfileSetListDataModel> _data = new List<GetAgentProfileSetListDataModel>();
        [JsonProperty(PropertyName = "data")]
        public List<GetAgentProfileSetListDataModel> Data { get { return _data; } set { _data = value; } }

    }

    public class GetAgentProfileSetListDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCode")]
        public string AgentCode { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "useDefaultSet")]
        public string UseDefaultSet { get; set; }
    }
}