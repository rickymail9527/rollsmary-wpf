using Newtonsoft.Json;
using System.Collections.Generic;
namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 18.5.2 Get Agent Profile BPlayRatio  Comp List  B仔佔成-地區（澳門） 
    /// </summary>
    public class GetAgentProfileBPlayRatioCompListRp : ResponseBaseModel {
        private GetAgentProfileBPlayRatioCompDataModel _data = new GetAgentProfileBPlayRatioCompDataModel();
        [JsonProperty(PropertyName = "data")]
        public GetAgentProfileBPlayRatioCompDataModel Data { get { return _data; } set { _data = value; } }
    }
    public class GetAgentProfileBPlayRatioCompDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "profileTranType")]
        public string ProfileTranType { get; set; }

        [JsonProperty(PropertyName = "locationGrp")]
        public string LocationGrp { get; set; }

        [JsonProperty(PropertyName = "useAdvanced")]
        public string UseAdvanced { get; set; }

        private List<GetAgentProfileBPlayRatioCompCommListModel> _commList = new List<GetAgentProfileBPlayRatioCompCommListModel>();
        [JsonProperty(PropertyName = "commList")]
        public List<GetAgentProfileBPlayRatioCompCommListModel> CommList { get { return _commList; } set { _commList = value; } }

    }
    public class GetAgentProfileBPlayRatioCompCommListModel {
        [JsonProperty(PropertyName = "compNo")]
        public int CompNo { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public string CageCodeIn { get; set; }

        [JsonProperty(PropertyName = "cageCName")]
        public string CageCName { get; set; }

        [JsonProperty(PropertyName = "useAdvancedComp")]
        public string UseAdvancedComp { get; set; }

        [JsonProperty(PropertyName = "canBPlayMaxRatio")]
        public string CanBPlayMaxRatio { get; set; }
    }
}