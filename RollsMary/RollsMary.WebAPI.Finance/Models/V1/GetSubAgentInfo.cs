using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetSubAgentInfoRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }
    }

    public class GetSubAgentInfoRp {
        [JsonProperty(PropertyName = "agentCode")]
        public string wAgentCode { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string wAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "nationalityCodeTT")]
        public string wNationalityCodeTT { get; set; }

        [JsonProperty(PropertyName = "nationalityCode")]
        public string wNationalityCode { get; set; }

        [JsonProperty(PropertyName = "nationality")]
        public string wNationality { get; set; }

        [JsonProperty(PropertyName = "sex")]
        public string wSex { get; set; }

        [JsonProperty(PropertyName = "accountTypeCodeTT")]
        public string wAccountTypeCodeTT { get; set; }

        [JsonProperty(PropertyName = "accountTypeCode")]
        public string wAccountTypeCode { get; set; }

        [JsonProperty(PropertyName = "accountType")]
        public string wAccountType { get; set; }

        [JsonProperty(PropertyName = "crtTimestamp")]
        public DateTime? wCreateDate { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string wTel { get; set; }

        [JsonProperty(PropertyName = "telSMS")]
        public string wTelSMS { get; set; }

        [JsonProperty(PropertyName = "telSMSRoll")]
        public string wTelSMSRoll { get; set; }

        [JsonProperty(PropertyName = "idNo")]
        public string wIDNo { get; set; }
    }
}