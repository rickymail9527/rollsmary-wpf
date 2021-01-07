using Newtonsoft.Json;
namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.5.2 Get Agent Profile BPlayRatio  Comp List  B仔佔成-地區（澳門）  
    /// </summary>
    public class GetAgentProfileBPlayRatioCompListRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "profileTranType")]
        public string ProfileTranType { get; set; }

        [JsonProperty(PropertyName = "locationGrp")]
        public string LocationGrp { get; set; }

    }
}