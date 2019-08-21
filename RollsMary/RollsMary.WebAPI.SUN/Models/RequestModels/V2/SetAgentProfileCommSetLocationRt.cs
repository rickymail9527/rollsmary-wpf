using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.4.4 Set AgentProfile CommSet Location 佣金設定-地區 Set
    /// </summary>
    public class SetAgentProfileCommSetLocationRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "lvlAgentCodeIn")]
        public string LvlAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "rollTypeGroup")]
        public string RollTypeGroup { get; set; }

        [JsonProperty(PropertyName = "useAdvanced")]
        public string UseAdvanced { get; set; }

        private List<SetAgentProfileCommSetLocationCommListModel> _commList = new List<SetAgentProfileCommSetLocationCommListModel>();
        [JsonProperty(PropertyName = "commList")]
        public List<SetAgentProfileCommSetLocationCommListModel> CommList { get { return _commList; } set { _commList = value; } }


    }

    public class SetAgentProfileCommSetLocationCommListModel {
        [JsonProperty(PropertyName = "locationGrp")]
        public string LocationGrp { get; set; }

        [JsonProperty(PropertyName = "useAdvancedLoc")]
        public string UseAdvancedLoc { get; set; }

        [JsonProperty(PropertyName = "commRateNextMonth")]
        public decimal? CommRateNextMonth { get; set; }

        [JsonProperty(PropertyName = "havePoint")]
        public string HavePoint { get; set; }
    }
}