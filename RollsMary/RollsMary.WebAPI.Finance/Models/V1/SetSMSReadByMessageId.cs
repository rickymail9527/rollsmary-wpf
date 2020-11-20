using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class SetSMSReadByMessageIdRt {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int pCompNo { get; set; }



        [JsonProperty(PropertyName = "messageIdList")]
        public List<SMSReadByMessageIdModel> pSMSReadByMessageIdList { get; set; }
    }

    public class SMSReadByMessageIdModel {
        [JsonProperty(PropertyName = "messageId")]
        public string messageId { get; set; }

        [JsonProperty(PropertyName = "smsType")]
        public string smsType { get; set; }

    }


    public class SetSMSReadByMessageIdRp {
     
    }

}