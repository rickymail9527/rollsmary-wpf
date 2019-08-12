using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    [JsonObject]
    [Validator(typeof(GetEAgentMDInfoRtValidator))]
    public class GetEAgentMDInfoRt
    {
        [JsonProperty("refRID")]
        public long RefRID { get; set; }
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty("idNo")]
        public string IDNo { get; set; }
        [JsonProperty("isNew")]
        public IsNew IsNew { get; set; }
    }
}