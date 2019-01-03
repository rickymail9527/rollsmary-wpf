using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels {
    public class TelebetCustLoginRt {
        [JsonProperty(PropertyName = "telbCustomerId")]
        public string pTelbCustomerID { get; set; }

        [JsonProperty(PropertyName = "password")]
        public string pPassword { get; set; }

        [JsonProperty(PropertyName = "byPassLogin")]
        public char pByPassLogin { get; set; }

    }
}