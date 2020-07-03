using RollsMary.Share.Helper;
using Newtonsoft.Json;

namespace RollsMary.WebAPI.SC.Models.ResponseModel {
    public class SC_GetAgentInfoByQRRp : WsMsg {
        public int wCode { get; set; }
        [JsonProperty(PropertyName = "message")]
        public string wMessage { get; set; }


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

        [JsonProperty(PropertyName = "wAuSunTrip")]
        public bool? wAuSunTrip { get; set; }
        [JsonProperty(PropertyName = "wAuShopping")]
        public bool? wAuShopping { get; set; }
        [JsonProperty(PropertyName = "wAuRest")]
        public bool? wAuRest { get; set; }
        [JsonProperty(PropertyName = "out_line")]
        public bool? wOutLine { get; set; }
        [JsonProperty(PropertyName = "IVR_locked")]
        public bool? wIVRLocked { get; set; }
    }
}