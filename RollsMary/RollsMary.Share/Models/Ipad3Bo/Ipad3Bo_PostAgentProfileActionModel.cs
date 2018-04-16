using Newtonsoft.Json;

namespace RollsMary.Share.Models {

    public class Ipad3Bo_PostAgentProfileActionModel : Ipad3BoModel {


        [JsonProperty(PropertyName = "agent_type_AP")]
        public string pAgentType_AP { get; set; }

        [JsonProperty(PropertyName = "gender")]
        public string pGender { get; set; }
    }
}