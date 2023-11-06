using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class SendTelebetSMSRt {
        /* 傳參數ParamIn
            customerRid : 3300020144
            smsType: "ResendPw" / "ResetPw" / "CreateLogin"
            
        */
        [JsonProperty(PropertyName = "customerRid")]
        public long CustomerRID { get; set; }

        [JsonProperty(PropertyName = "smsType")]
        public string SMSType { get; set; }
    }
}