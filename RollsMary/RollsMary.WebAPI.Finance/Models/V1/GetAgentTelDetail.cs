using Newtonsoft.Json;
using System.Collections.Generic;
using System;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetAgentTelDetailRt {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

    }

    public class GetAgentTelDetailRp {

        [JsonProperty(PropertyName = "crtTimestamp")]
        public DateTime CrtTimestamp { get; set; }

        [JsonProperty(PropertyName = "activateDT")]
        public DateTime? ActivateDt { get; set; }

        [JsonProperty(PropertyName = "lastResetPwDT")]
        public DateTime? LastResetPwDt { get; set; }

        [JsonProperty(PropertyName = "lastLoginDT")]
        public DateTime? LastLoginDt { get; set; }

    }
}