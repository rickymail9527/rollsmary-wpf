using Newtonsoft.Json;
using System.Collections.Generic;
namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 18.4.1 Get Agent Profile CommSet List   佣金設定
    /// </summary>
    public class GetAgentProfileCommSetListRp : ResponseBaseModel {
        private GetAgentProfileCommSetDataModel _data = new GetAgentProfileCommSetDataModel();
        [JsonProperty(PropertyName = "data")]
        public GetAgentProfileCommSetDataModel Data { get { return _data; } set { _data = value; } }
    }
    public class GetAgentProfileCommSetDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "profileTranType")]
        public string ProfileTranType { get; set; }

        private List<GetAgentProfileCommSetCommListModel> _commList = new List<GetAgentProfileCommSetCommListModel>();
        [JsonProperty(PropertyName = "commList")]
        public List<GetAgentProfileCommSetCommListModel> CommList { get { return _commList; } set { _commList = value; } }

    }

    public class GetAgentProfileCommSetCommListModel {
        [JsonProperty(PropertyName = "rollTypeGroup")]
        public string RollTypeGroup { get; set; }

        [JsonProperty(PropertyName = "useAdvanced")]
        public string UseAdvanced { get; set; }

        [JsonProperty(PropertyName = "commRateCurrMonth")]
        public decimal CommRateCurrMonth { get; set; }

        [JsonProperty(PropertyName = "commRateNextMonth")]
        public decimal? CommRateNextMonth { get; set; }

        [JsonProperty(PropertyName = "defaultCommRate")]
        public decimal? DefaultCommRate { get; set; }

    }
}