using Newtonsoft.Json;
namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.2.2 Set Agent Profile OverdueMarkerSet  下線過期出碼通知
    /// </summary>
    public class SetAgentProfileOverdueMarkerSetRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "isOverdueMarkerNotify")]
        public string IsOverdueMarkerNotify { get; set; }

        [JsonProperty(PropertyName = "iOUOverdueDay")]
        public int IOUOverdueDay { get; set; }

        [JsonProperty(PropertyName = "overIOUAmout")]
        public decimal OverIOUAmout { get; set; }

        [JsonProperty(PropertyName = "isChipBNotify")]
        public string IsChipBNotify { get; set; }

        [JsonProperty(PropertyName = "isReturnIOUNotify")]
        public string IsReturnIOUNotify { get; set; }

        [JsonProperty(PropertyName = "isCashInRolling")]
        public string IsCashInRolling { get; set; }

    }
}