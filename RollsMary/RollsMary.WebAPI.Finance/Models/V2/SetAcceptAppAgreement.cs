using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class SetAcceptAppAgreementRt : BaseRt {
        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "isAgree")]
        public string pIsAgree { get; set; }
    }

    public class SetAcceptAppAgreementRp {

    }
}