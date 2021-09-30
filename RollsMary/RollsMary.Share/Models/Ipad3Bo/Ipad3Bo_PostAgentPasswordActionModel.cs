using Newtonsoft.Json;
using System.ComponentModel;

namespace RollsMary.Share.Models {

    public class Ipad3Bo_PostAgentPasswordActionModel : Ipad3BoModel {

        [JsonProperty(PropertyName = "action")]
        public string pAction { get; set; }

        [JsonProperty(PropertyName = "verify_digits")]        
        public string pverify_digits { get; set; }
    }
}