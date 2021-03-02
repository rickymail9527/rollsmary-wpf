using Newtonsoft.Json;
using RollsMary.WebAPI.CISCO.DataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.CISCO.Models {

    public class GetAgentOtpRt {
        [JsonProperty(PropertyName = "license_key")]
        public string LicenseKey { get; set; }
        [JsonProperty(PropertyName = "country_code")]
        public string DialCode { get; set; }
        [JsonProperty(PropertyName = "tel_no")]
        public string Tel { get; set; }
        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }
    }

    public class GetAgentOtpRp {
        [JsonProperty(PropertyName = "otp")]
        public string OTP { get; set; }
        [JsonProperty(PropertyName = "ref_id")]
        public long FinanceAppsApiAuthTranRID { get; set; }
        [JsonProperty(PropertyName = "uuid")]
        public string ReferGuid { get; set; }
        [JsonProperty(PropertyName = "code")]
        public string Code { get; set; }
        [JsonProperty(PropertyName = "msg")]
        public string Msg { get; set; }
    }

    public class SetRequestIdModel {
        public string LicenseKey { get; set; }
        public string RecType { get; set; }
        public string ProcessType { get; set; }
        public string AppsId { get; set; }
        public string DialCode { get; set; }
        public string Tel { get; set; }
        public string AgentCodeIn { get; set; }
        public string AgentCodeIn_Auth { get; set; }
        public string ReferGuid { get; set; }
        public string QueryStr { get; set; }
        public string PasswordType { get; set; }
    }
}