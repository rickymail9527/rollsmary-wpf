using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels
{
    public class GetTelebetAgentWalletTranRt
    {
        [JsonProperty(PropertyName = "agentCode")]
        public string pAgentCode { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "fromDate")]
        public System.DateTime? pFDate { get; set; }

        [JsonProperty(PropertyName = "toDate")]
        public System.DateTime? pTDate { get; set; }

    }
}