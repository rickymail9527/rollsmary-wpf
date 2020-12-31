using Newtonsoft.Json;
namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.2.3 Set Agent Profile OverdueMarkerSet Confirm 下線過期出碼通知 確認
    /// </summary>
    public class SetAgentProfileOverdueMarkerSetConfirmRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "firstPlace")]
        public string FirstPlace { get; set; }

        [JsonProperty(PropertyName = "thirdPlace")]
        public string ThirdPlace { get; set; }

        [JsonProperty(PropertyName = "fifthPlace")]
        public string FifthPlace { get; set; }

        [JsonProperty(PropertyName = "seventhPlace")]
        public string SeventhPlace { get; set; }
    }
}