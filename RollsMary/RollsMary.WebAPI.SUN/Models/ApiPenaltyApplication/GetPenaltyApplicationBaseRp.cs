using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiPenaltyApplication {
    public abstract class GetPenaltyApplicationBaseRp : GetAgentApplicationBaseRp {
        [JsonProperty("dtl")]
        public List<GetPenaltyApplicationBaseDtlResultRp> Dtl { get; set; }
    }
}