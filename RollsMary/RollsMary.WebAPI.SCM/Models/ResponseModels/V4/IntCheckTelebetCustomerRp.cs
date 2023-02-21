using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V4 {
    public class IntCheckTelebetCustomerRp {
        [JsonProperty(PropertyName = "loginPw")]
        public string LoginPw { get; set; }
    }
}