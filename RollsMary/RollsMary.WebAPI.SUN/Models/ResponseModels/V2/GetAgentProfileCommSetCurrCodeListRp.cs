using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 18.4.4  Get Agent Profile CommSet CurrCode List   佣金設定-按貨幣 
    /// </summary>
    public class GetAgentProfileCommSetCurrCodeListRp : ResponseBaseModel {
        private GetAgentProfileCommSetCurrCodeDataModel _data = new GetAgentProfileCommSetCurrCodeDataModel();
        [JsonProperty(PropertyName = "data")]
        public GetAgentProfileCommSetCurrCodeDataModel Data { get { return _data; } set { _data = value; } }
    }

    public class GetAgentProfileCommSetCurrCodeDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "profileTranType")]
        public string ProfileTranType { get; set; }

        [JsonProperty(PropertyName = "rollTypeGroup")]
        public string RollTypeGroup { get; set; }

        [JsonProperty(PropertyName = "useAdvanced")]
        public string UseAdvanced { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int CompNo { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public string CageCodeIn { get; set; }

        private List<GetAgentProfileCommSetCurrCodeCommListModel> _commList = new List<GetAgentProfileCommSetCurrCodeCommListModel>();
        [JsonProperty(PropertyName = "commList")]
        public List<GetAgentProfileCommSetCurrCodeCommListModel> CommList { get { return _commList; } set { _commList = value; } }

    }

    public class GetAgentProfileCommSetCurrCodeCommListModel {
        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "useAdvancedCurrCode")]
        public string UseAdvancedCurrCode { get; set; }

        [JsonProperty(PropertyName = "commRateCurrMonth")]
        public decimal CommRateCurrMonth { get; set; }

        [JsonProperty(PropertyName = "commRateNextMonth")]
        public decimal? CommRateNextMonth { get; set; }

        [JsonProperty(PropertyName = "havePoint")]
        public string HavePoint { get; set; }

        [JsonProperty(PropertyName = "defaultCommRate")]
        public decimal? DefaultCommRate { get; set; }
    }
}