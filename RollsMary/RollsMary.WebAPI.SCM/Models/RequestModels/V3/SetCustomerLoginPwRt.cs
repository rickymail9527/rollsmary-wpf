using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class SetCustomerLoginPwRt {
        [JsonProperty(PropertyName = "customerRid")]
        public long pCustomerRID { get; set; }

        [JsonProperty(PropertyName = "oldPassword")]
        public string pOldPassword { get; set; }

        [JsonProperty(PropertyName = "newPassword")]
        public string pNewPassword { get; set; }
    }
}