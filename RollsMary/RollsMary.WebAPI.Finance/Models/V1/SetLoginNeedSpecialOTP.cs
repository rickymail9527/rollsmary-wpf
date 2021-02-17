using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class SetLoginNeedSpecialOTPRt {
        //[JsonProperty(PropertyName = "agentCodeIn")]
        //public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        //[JsonProperty(PropertyName = "appsId")]
        //public string pAppsId { get; set; }

        [JsonProperty(PropertyName = "needSpecialOTP")]
        public string pNeedSpecialOTP { get; set; }

        [JsonProperty(PropertyName = "inactiveLogout")]
        public string InactiveLogout { get; set; }

        [JsonProperty(PropertyName = "needAuth")]
        public string NeedAuth { get; set; }

        [JsonProperty(PropertyName = "actionCd")]
        public string pActionCode { get; set; }
    }

    public class SetLoginNeedSpecialOTPModel {
       
        public string DialCode { get; set; }

        public string Tel { get; set; }

        //public string AgentCodeIn { get; set; }


        //public string AppsPassword { get; set; }

        //public string AppsPrivatePassword { get; set; }

        public string RecordState { get; set; }

        public string NeedSpecialOTP { get; set; }

        public string InactiveLogout { get; set; }

        public string NeedAuth { get; set; }

        public long? UpdBy { get; set; }
    }


    public class SetLoginNeedSpecialOTPRp {
        //[JsonProperty(PropertyName = "agentCodeIn")]
        //public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

        [JsonProperty(PropertyName = "needSpecialOTP")]
        public string NeedSpecialOTP { get; set; }

        [JsonProperty(PropertyName = "inactiveLogout")]
        public string InactiveLogout { get; set; }

        [JsonProperty(PropertyName = "needAuth")]
        public string NeedAuth { get; set; }

    }

}