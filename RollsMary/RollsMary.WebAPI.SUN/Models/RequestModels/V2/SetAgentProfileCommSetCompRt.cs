using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.4.6 Set AgentProfile CommSet Comp 佣金設定-公司 Set
    /// </summary>
    public class SetAgentProfileCommSetCompRt {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "lvlAgentCodeIn")]
        public string LvlAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "rollTypeGroup")]
        public string RollTypeGroup { get; set; }

        [JsonProperty(PropertyName = "useAdvanced")]
        public string UseAdvanced { get; set; }

        [JsonProperty(PropertyName = "locationGrp")]
        public string LocationGrp { get; set; }

        private List<SetAgentProfileCommSetCompCommListModel> _commList = new List<SetAgentProfileCommSetCompCommListModel>();
        [JsonProperty(PropertyName = "commList")]
        public List<SetAgentProfileCommSetCompCommListModel> CommList { get { return _commList; } set { _commList = value; } }


    }

    public class SetAgentProfileCommSetCompCommListModel {
        [JsonProperty(PropertyName = "compNo")]
        public int CompNo { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public string CageCodeIn { get; set; }

        [JsonProperty(PropertyName = "useAdvancedComp")]
        public string UseAdvancedComp { get; set; }

        [JsonProperty(PropertyName = "commRateNextMonth")]
        public decimal? CommRateNextMonth { get; set; }

        [JsonProperty(PropertyName = "havePoint")]
        public string HavePoint { get; set; }
    }
}