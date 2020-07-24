using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;
using System.Collections.Generic;
using static RollsMary.Share.Global.Constants.AgentApplication;

namespace RollsMary.WebAPI.SUN.Models.AgentApplication {
    [JsonObject]
    [Validator(typeof(GetAgentApplicationListByStatusRtValidator))]
    public class GetAgentApplicationListByStatusRt {
        public OptionListKey? MainTypeRecType { get; protected set; }
        [JsonProperty("userID")]
        public long UserID { get; set; }
        [JsonProperty("subRecTypes")]
        public List<SubRecType> SubRecTypes { get; set; }
        [JsonProperty("recStatusKeys")]
        public List<AgentApplicationStatus> RecStatusKeys { get; set; }
        [JsonProperty("keywords")]
        public string Keywords { get; set; }
        [JsonProperty("page")]
        public int Page { get; set; }
        [JsonProperty("pageSize")]
        public int PageSize { get; set; }
    }
}