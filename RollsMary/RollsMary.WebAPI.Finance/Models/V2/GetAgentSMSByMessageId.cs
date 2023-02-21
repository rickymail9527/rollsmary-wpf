using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentSMSByMessageIdRt : BaseRt {

        [JsonProperty(PropertyName = "messageId")]
        public string pMessageID { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "smsType")]
        public string pSMSType { get; set; }
    }


    public class GetAgentSMSByMessageIdRp {
        [JsonProperty(PropertyName = "messageId")]
        public long? wMessageID { get; set; }

        [JsonProperty(PropertyName = "msg")]
        public string wMessage { get; set; }

        [JsonProperty(PropertyName = "crtTimestamp")]
        public DateTime? wSendDateTime { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string wTel { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int? wCompNo { get; set; }

        [JsonProperty(PropertyName = "compCName")]
        public string wCompCName { get; set; }

        [JsonProperty(PropertyName = "smsType")]
        public string wSMSType { get; set; }

        [JsonProperty(PropertyName = "smsTypeTitle")]
        public string wSMSTypeName { get; set; }
    }

}