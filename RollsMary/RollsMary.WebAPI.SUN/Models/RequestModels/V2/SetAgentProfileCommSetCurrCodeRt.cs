using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    ///  18.4.8 Set AgentProfile CommSet CurrCode 佣金設定-貨幣 Set
    /// </summary>
    public class SetAgentProfileCommSetCurrCodeRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "lvlAgentCodeIn")]
        public string LvlAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "rollTypeGroup")]
        public string RollTypeGroup { get; set; }

        [JsonProperty(PropertyName = "useAdvanced")]
        public string UseAdvanced { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int CompNo { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public string CageCodeIn { get; set; }

        private List<SetAgentProfileCommSetCurrCodeCommListModel> _commList = new List<SetAgentProfileCommSetCurrCodeCommListModel>();
        [JsonProperty(PropertyName = "commList")]
        public List<SetAgentProfileCommSetCurrCodeCommListModel> CommList { get { return _commList; } set { _commList = value; } }


    }

    public class SetAgentProfileCommSetCurrCodeCommListModel {

        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "useAdvancedCurrCode")]
        public string UseAdvancedCurrCode { get; set; }

        [JsonProperty(PropertyName = "commRateNextMonth")]
        public decimal? CommRateNextMonth { get; set; }

        [JsonProperty(PropertyName = "havePoint")]
        public string HavePoint { get; set; }
    }
}