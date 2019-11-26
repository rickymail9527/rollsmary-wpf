using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.5.4 Set Agent Profile BPlayRatio  Location  B仔佔成-地區（澳門） 
    /// </summary>
    public class SetAgentProfileBPlayRatioLocationRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "lvlAgentCodeIn")]
        public string LvlAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "locationGrp")]
        public string LocationGrp { get; set; }


        [JsonProperty(PropertyName = "useAdvanced")]
        public string UseAdvanced { get; set; }

        private List<SetAgentProfileBPlayRatioLocationCommListModel> _commList = new List<SetAgentProfileBPlayRatioLocationCommListModel>();
        [JsonProperty(PropertyName = "commList")]
        public List<SetAgentProfileBPlayRatioLocationCommListModel> CommList { get { return _commList; } set { _commList = value; } }
    }
    public class SetAgentProfileBPlayRatioLocationCommListModel {
        [JsonProperty(PropertyName = "compNo")]
        public int CompNo { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public string CageCodeIn { get; set; }

        [JsonProperty(PropertyName = "useAdvancedComp")]
        public string UseAdvancedComp { get; set; }

        [JsonProperty(PropertyName = "canBPlayMaxRatio")]
        public string CanBPlayMaxRatio { get; set; }
    }
}