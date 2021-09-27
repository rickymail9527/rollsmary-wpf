using Newtonsoft.Json;
using System.Collections.Generic;


namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class SetVerifyAllPassRt {
        [JsonProperty(PropertyName = "licenseKey")]
        public string pLicenseKey { get; set; }

        [JsonProperty(PropertyName = "sysSource")]
        public string pSysSource { get; set; }

        [JsonProperty(PropertyName = "sysFunction")]
        public string pSysFunction { get; set; }

        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeInAuth")]
        public string pAgentCodeIn_Auth { get; set; }

        [JsonProperty(PropertyName = "requestId")]
        public long pRequestId { get; set; }

        [JsonProperty(PropertyName = "appsPassword")]
        public string pAppsPassword { get; set; }

        [JsonProperty(PropertyName = "oneTimePassword")]
        public string pOneTimePassword { get; set; }

        [JsonProperty(PropertyName = "ivrPassword")]
        public string pIVRPassword { get; set; }

        [JsonProperty(PropertyName = "newIvrPassword")]
        public string pIVRPasswordNew { get; set; }

        [JsonProperty(PropertyName = "appsPrivatePassword")]
        public string pAppsPrivatePassword { get; set; }

        [JsonProperty(PropertyName = "newAppsPrivatePassword")]
        public string pNewAppsPrivatePassword { get; set; }

        [JsonProperty(PropertyName = "actionType")]
        public string pActionType { get; set; }

        [JsonProperty(PropertyName = "oldAppsPassword")]
        public string pOldAppsPassword { get; set; }

        [JsonProperty(PropertyName = "newAppsPassword")]
        public string pNewAppsPassword { get; set; }

        [JsonProperty(PropertyName = "appType")]
        public string pAppType { get; set; }


    }

    public class SetVerifyAllPassRp {
        [JsonProperty(PropertyName = "data")]
        public string Data { get; set; } //json格式
    }

    public class OTPLoginModel {
        [JsonProperty(PropertyName = "isPrivate")]
        public bool IsPrivate { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<TelLoginModel> DataList { get; set; } //json格式
    }

    public class SetVerifyAllPassModel {
        public string LicenseKey { get; set; }

        public string RecType { get; set; }

        public string ProcessType { get; set; }

        public string AppsId { get; set; }

        public string DialCode { get; set; }

        public string Tel { get; set; }

        public string AgentCodeIn { get; set; }

        public string AgentCodeIn_Auth { get; set; }

        public long RequestID { get; set; }

        public string OneTimePassword { get; set; }

        public string IVRPassword { get; set; }

        public string QueryStr { get; set; }
    }

}