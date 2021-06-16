using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 18.4.2 Get Agent Profile CommSet Location List    佣金設定-地区(按佣金類型股本/現金/簽碼列出應類型所有地區)
    /// </summary>
    public class GetAgentProfileCommSetLocationListRp : ResponseBaseModel {
        private GetAgentProfileCommSetLocationDataModel _data = new GetAgentProfileCommSetLocationDataModel();
        [JsonProperty(PropertyName = "data")]
        public GetAgentProfileCommSetLocationDataModel Data { get { return _data; } set { _data = value; } }
    }
    public class GetAgentProfileCommSetLocationDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "profileTranType")]
        public string ProfileTranType { get; set; }

        [JsonProperty(PropertyName = "rollTypeGroup")]
        public string RollTypeGroup { get; set; }

        [JsonProperty(PropertyName = "useAdvanced")]
        public string UseAdvanced { get; set; }

        private List<GetAgentProfileCommSetLocationCommListModel> _commList = new List<GetAgentProfileCommSetLocationCommListModel>();
        [JsonProperty(PropertyName = "commList")]
        public List<GetAgentProfileCommSetLocationCommListModel> CommList { get { return _commList; } set { _commList = value; } }

    }

    public class GetAgentProfileCommSetLocationCommListModel {
        [JsonProperty(PropertyName = "locationGrp")]
        public string LocationGrp { get; set; }

        [JsonProperty(PropertyName = "locationGrpName")]
        public string LocationGrpName { get; set; }


        [JsonProperty(PropertyName = "useAdvancedLoc")]
        public string UseAdvancedLoc { get; set; }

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