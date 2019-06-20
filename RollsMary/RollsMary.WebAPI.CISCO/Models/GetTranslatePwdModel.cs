using Newtonsoft.Json;

namespace RollsMary.WebAPI.CISCO.Models {
    public class GetTranslatePwdModel {
        [JsonProperty(PropertyName = "agent_encrypt_pwd")]
        public string wAgentEncryptPwd { get; set; }

        [JsonProperty(PropertyName = "cisco_encrypt_pwd")]
        public string wCiscoEncryptPwd { get; set; }
    }
}