using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class ResetPasswordRt {
        /* 傳參數ParamIn
            userType : "AGENT" / "CUST" / "FOLL"
            agentCodeIn："1000031235"
            customerRid : 3300020144
        */
        [JsonProperty(PropertyName = "userType")]
        public string UserType { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "customerRid")]
        public long CustomerRID { get; set; }
    }
}