using Newtonsoft.Json;

namespace RollsMary.Share.Models {

    public class Ipad3BoModel {

        [JsonProperty(PropertyName = "token")]
        public string ptoken { get; set; }

        [JsonProperty(PropertyName = "device")]
        public string pdevice { get; set; }

        [JsonProperty(PropertyName = "agent_code")]
        public string wAgentCode { get; set; }

        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agent_name")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "agent_level")]
        public string wAccountType { get; set; }

        [JsonProperty(PropertyName = "agent_language")]
        public string wLanguage { get; set; }

    }
}