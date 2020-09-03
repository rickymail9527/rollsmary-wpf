using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.RequestModels {
    public class SUNPOS_GetAgentQRCodeImageRt {
        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "device_id")]
        public string wDeviceId { get; set; }

        [JsonProperty(PropertyName = "sys_source")]
        public string wSysSource { get; set; }
    }
}