using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;
using System.Collections.Generic;
using static RollsMary.Share.Global.Constants.AgentApplication;

namespace RollsMary.WebAPI.SUN.Models.AgentApplication {
    [JsonObject]
    [Validator(typeof(GetAgentApplicationTotalByStatusRtValidator))]
    public class GetAgentApplicationTotalByStatusRt {
        public OptionListKey? MainTypeRecType { get; protected set; }
        [JsonProperty("userID")]
        public long UserID { get; set; }
        [JsonProperty("subRecTypes")]
        public List<SubRecType> SubRecTypes { get; set; }
        [JsonProperty("keywords")]
        public string Keywords { get; set; }
    }
}