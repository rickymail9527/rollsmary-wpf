using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class FinAppUserActiveAccountByQRCodeRt {
        [JsonProperty(PropertyName = "qrCodeStr")]
        public string pQRCodeStr { get; set; }

        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        [JsonProperty(PropertyName = "deviceName")]
        public string pDeviceName { get; set; }

        [JsonProperty(PropertyName = "deviceType")]
        public string pDeviceType { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "appType")]
        public string pAppType { get; set; }

    }

    public class FinAppUserActiveAccountByQRCodeRp {
        [JsonProperty(PropertyName = "serectStr")]
        public string SerectStr { get; set; }
    }
}