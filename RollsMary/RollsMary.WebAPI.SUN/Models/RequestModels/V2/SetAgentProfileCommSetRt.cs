using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.4.2 Set Agent Profile CommSet    佣金設定
    /// </summary>
    public class SetAgentProfileCommSetRt {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "lvlAgentCodeIn")]
        public string LvlAgentCodeIn { get; set; }

        private List<SetAgentProfileCommSetCommListModel> _commList = new List<SetAgentProfileCommSetCommListModel>();
        [JsonProperty(PropertyName = "commList")]
        public List<SetAgentProfileCommSetCommListModel> CommList {
            get { return _commList; }
            set {
                _commList = value;
            }
        }


    }

    public class SetAgentProfileCommSetCommListModel {
        [JsonProperty(PropertyName = "rollTypeGroup")]
        public string RollTypeGroup { get; set; }

        [JsonProperty(PropertyName = "useAdvanced")]
        public string UseAdvanced { get; set; }

        [JsonProperty(PropertyName = "commRateNextMonth")]
        public decimal CommRateNextMonth { get; set; }
    }
}