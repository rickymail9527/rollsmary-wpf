using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    ///  18.4.3 Get Agent Profile CommSet Comp List   佣金設定-公司(按地區列表該地區所有公司)
    /// </summary>
    public class GetAgentProfileCommSetCompListRp : ResponseBaseModel {
        private GetAgentProfileCommSetCompDataModel _data = new GetAgentProfileCommSetCompDataModel();
        [JsonProperty(PropertyName = "data")]
        public GetAgentProfileCommSetCompDataModel Data { get { return _data; } set { _data = value; } }
    }

    public class GetAgentProfileCommSetCompDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "profileTranType")]
        public string ProfileTranType { get; set; }

        [JsonProperty(PropertyName = "rollTypeGroup")]
        public string RollTypeGroup { get; set; }

        [JsonProperty(PropertyName = "useAdvanced")]
        public string UseAdvanced { get; set; }

        [JsonProperty(PropertyName = "locationGrp")]
        public string LocationGrp { get; set; }

        private List<GetAgentProfileCommSetCompCommListModel> _commList = new List<GetAgentProfileCommSetCompCommListModel>();
        [JsonProperty(PropertyName = "commList")]
        public List<GetAgentProfileCommSetCompCommListModel> CommList { get { return _commList; } set { _commList = value; } }

    }

    public class GetAgentProfileCommSetCompCommListModel {
        [JsonProperty(PropertyName = "compNo")]
        public int CompNo { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public string CageCodeIn { get; set; }

        [JsonProperty(PropertyName = "cageCName")]
        public string CageCName { get; set; }

        [JsonProperty(PropertyName = "useAdvancedComp")]
        public string UseAdvancedComp { get; set; }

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