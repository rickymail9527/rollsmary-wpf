using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1
{
    public class SetAgentTelSysStatusRt
    {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "sysStatus")]
        public string pSysStatus { get; set; }

        [JsonProperty(PropertyName = "actionCd")]
        public string pActionCode { get; set; }
    }

    public class SetAgentTelSysStatusRp
    {
    }
    
}
