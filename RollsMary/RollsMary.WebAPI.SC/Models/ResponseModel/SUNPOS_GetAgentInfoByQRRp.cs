using Newtonsoft.Json;
using RollsMary.Share.Models;

namespace RollsMary.WebAPI.SC.Models.ResponseModel {
    public class SUNPOS_GetAgentInfoByQRRp : SUNPOS_BaseModel {
        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agent_codein_auth")]
        public string wAgentCodeIn_Auth { get; set; }

        [JsonProperty(PropertyName = "agent_code")]
        public string wAgentCode { get; set; }

        [JsonProperty(PropertyName = "identity")]
        public string wIdentity { get; set; }

        [JsonProperty(PropertyName = "agent_name")]
        public string wAgentName { get; set; }

        [JsonProperty(PropertyName = "au_sun_trip")]
        public bool? wAuSunTrip { get; set; }

        [JsonProperty(PropertyName = "au_shopping")]
        public bool? wAuShopping { get; set; }

        [JsonProperty(PropertyName = "au_rest")]
        public bool? wAuRest { get; set; }

        [JsonProperty(PropertyName = "out_line")]
        public bool? wOutLine { get; set; }

        [JsonProperty(PropertyName = "ivr_locked")]
        public bool? wIVRLocked { get; set; }
    }
}