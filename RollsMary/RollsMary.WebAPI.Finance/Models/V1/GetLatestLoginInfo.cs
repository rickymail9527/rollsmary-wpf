using System;
using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetLatestLoginInfoRt {
        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }


    }

    public class GetLatestLoginInfoRp {
        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "lastLoginDT")]
        public DateTime LoginDT { get; set; }

        [JsonProperty(PropertyName = "deviceName")]
        public string DeviceName { get; set; }

        [JsonProperty(PropertyName = "deviceType")]
        public string DeviceType { get; set; }
    }
}