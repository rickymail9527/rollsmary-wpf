using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 6. Get Agent Profile Set 下線戶口設定
    /// </summary>
    public class GetAgentProfileSetRp : ResponseBaseModel {
        private GetAgentProfileSetDataModel _data = new GetAgentProfileSetDataModel();
        [JsonProperty(PropertyName = "data")]
        public GetAgentProfileSetDataModel Data { get { return _data; } set { _data = value; } }

    }

    public class GetAgentProfileSetDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "useDefaultSet")]
        public string UseDefaultSet { get; set; }

        [JsonProperty(PropertyName = "callBeforeIOU")]
        public string CallBeforeIOU { get; set; }

        [JsonProperty(PropertyName = "creditAmt")]
        public decimal CreditAmt { get; set; }

        [JsonProperty(PropertyName = "creditDay")]
        public int CreditDay { get; set; }

        [JsonProperty(PropertyName = "notifyRollingCash")]
        public string NotifyRollingCash { get; set; }

        [JsonProperty(PropertyName = "receivePromoSMS")]
        public string ReceivePromoSMS { get; set; }

        [JsonProperty(PropertyName = "allowChipInvoice")]
        public string AllowChipInvoice { get; set; }

        [JsonProperty(PropertyName = "allowWithdrawWin")]
        public string AllowWithdrawWin { get; set; }

    }
}