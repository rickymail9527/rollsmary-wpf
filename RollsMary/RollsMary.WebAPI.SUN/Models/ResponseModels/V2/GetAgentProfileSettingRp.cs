using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 18.8  取得APP Setting(股東是否可在APP進行修改)
    /// </summary>
    public class GetAgentProfileSettingRp : ResponseBaseModel {
        private GetAgentProfileSettingDataModel _data = new GetAgentProfileSettingDataModel();
        [JsonProperty(PropertyName = "data")]
        public GetAgentProfileSettingDataModel Data { get { return _data; } set { _data = value; } }
    }
    public class GetAgentProfileSettingDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "enableAppsSetting")]
        public string EnableAppsSetting { get; set; }

        [JsonProperty(PropertyName = "isShareHolder")]
        public string IsShareHolder { get; set; }

    }
}