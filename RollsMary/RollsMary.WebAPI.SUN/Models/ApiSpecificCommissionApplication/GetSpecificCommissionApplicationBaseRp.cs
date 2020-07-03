using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiSpecificCommissionApplication {
    public abstract class GetSpecificCommissionApplicationBaseRp : GetAgentApplicationBaseRp {
        [JsonProperty("dtl")]
        public List<GetSpecificCommissionApplicationBaseDtlResultRp> Dtl { get; set; }
    }
}