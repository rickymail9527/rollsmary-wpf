

using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    public class GetEAgentMDLstRp : SUNCRMApiResponseBase
    {
        [JsonProperty("result")]
        public GetEAgentMDResult Result { get; set; }
    }
}