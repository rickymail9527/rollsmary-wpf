using Newtonsoft.Json;
using System.Collections.Generic;
namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.5.2 Set Agent Profile BPlayRatio  B仔佔成
    /// </summary>
    public class SetAgentProfileBPlayRatioRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "lvlAgentCodeIn")]
        public string LvlAgentCodeIn { get; set; }


        [JsonProperty(PropertyName = "useAdvanced")]
        public string UseAdvanced { get; set; }

        private List<SetAgentProfileBPlayRatioCommListModel> _commList = new List<SetAgentProfileBPlayRatioCommListModel>();
        [JsonProperty(PropertyName = "commList")]
        public List<SetAgentProfileBPlayRatioCommListModel> CommList { get { return _commList; } set { _commList = value; } }

    }
    public class SetAgentProfileBPlayRatioCommListModel {
        [JsonProperty(PropertyName = "locationGrp")]
        public string LocationGrp { get; set; }

        [JsonProperty(PropertyName = "useAdvancedLoc")]
        public string UseAdvancedLoc { get; set; }

        [JsonProperty(PropertyName = "canBPlayMaxRatio")]
        public string CanBPlayMaxRatio { get; set; }
    }
}