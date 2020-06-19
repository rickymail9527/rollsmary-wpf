using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication {
    public abstract class GetReturnedCommissionApplicationBaseRp : GetAgentApplicationBaseRp {
        [JsonProperty("dtl")]
        public List<GetReturnedCommissionApplicationBaseDtlResultRp> Dtl { get; set; }
    }
}