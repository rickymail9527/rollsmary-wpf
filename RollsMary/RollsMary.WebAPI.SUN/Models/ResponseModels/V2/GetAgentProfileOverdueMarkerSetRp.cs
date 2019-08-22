using Newtonsoft.Json;
namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 18.2.1 Get Agent Profile OverdueMarkerSet 下線過期出碼通知
    /// </summary>
    public class GetAgentProfileOverdueMarkerSetRp : ResponseBaseModel {
        private GetAgentProfileOverdueMarkerSetDataModel _data = new GetAgentProfileOverdueMarkerSetDataModel();
        [JsonProperty(PropertyName = "data")]
        public GetAgentProfileOverdueMarkerSetDataModel Data { get { return _data; } set { _data = value; } }
    }
    public class GetAgentProfileOverdueMarkerSetDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "isOverdueMarkerNotify")]
        public string IsOverdueMarkerNotify { get; set; }

        [JsonProperty(PropertyName = "iOUOverdueDay")]
        public int? IOUOverdueDay { get; set; }

        [JsonProperty(PropertyName = "overIOUAmt")]
        public decimal? OverIOUAmt { get; set; }

        [JsonProperty(PropertyName = "isChipBNotify")]
        public string IsChipBNotify { get; set; }

        [JsonProperty(PropertyName = "isReturnIOUNotify")]
        public string IsReturnIOUNotify { get; set; }

        [JsonProperty(PropertyName = "isCashInRolling")]
        public string IsCashInRolling { get; set; }

    }
}