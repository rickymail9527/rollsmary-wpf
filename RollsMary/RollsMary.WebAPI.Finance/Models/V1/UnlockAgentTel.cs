using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1
{
    public class UnlockAgentTelRt
    {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "processID")]
        public string pProcessID { get; set; }

        [JsonProperty(PropertyName = "actionCd")]
        public string pActionCode { get; set; }
    }

    public class UnlockAgentTelRp
    {
    }
}