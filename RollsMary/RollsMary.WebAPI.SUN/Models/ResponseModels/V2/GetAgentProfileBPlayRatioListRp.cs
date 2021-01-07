using Newtonsoft.Json;
using System.Collections.Generic;
namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 18.5.1 Get Agent Profile BPlayRatio List  B仔佔成
    /// </summary>
    public class GetAgentProfileBPlayRatioListRp : ResponseBaseModel {
        private GetAgentProfileBPlayRatioDataModel _data = new GetAgentProfileBPlayRatioDataModel();
        [JsonProperty(PropertyName = "data")]
        public GetAgentProfileBPlayRatioDataModel Data { get { return _data; } set { _data = value; } }
    }
    public class GetAgentProfileBPlayRatioDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "profileTranType")]
        public string ProfileTranType { get; set; }


        [JsonProperty(PropertyName = "useAdvanced")]
        public string UseAdvanced { get; set; }

        private List<GetAgentProfileBPlayRatioCommListModel> _commList = new List<GetAgentProfileBPlayRatioCommListModel>();
        [JsonProperty(PropertyName = "commList")]
        public List<GetAgentProfileBPlayRatioCommListModel> CommList { get { return _commList; } set { _commList = value; } }

    }
    public class GetAgentProfileBPlayRatioCommListModel {
        [JsonProperty(PropertyName = "locationGrp")]
        public string LocationGrp { get; set; }

        [JsonProperty(PropertyName = "locationGrpName")]
        public string LocationGrpName { get; set; }

        [JsonProperty(PropertyName = "useAdvancedLoc")]
        public string UseAdvancedLoc { get; set; }

        [JsonProperty(PropertyName = "canBPlayMaxRatio")]
        public string CanBPlayMaxRatio { get; set; }

    }
}