using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUNKitchen.Models {
    public class GetAgentPreferenceRt {
        [JsonProperty("type")]
        public string pRelateTable { get; set; }

        [JsonProperty("relateRid")]
        public long pRelateRid { get; set; }
    }

    public class GetAgentPreferenceRp : ApiResponseBase {
        [JsonProperty("result")]
        public PreferenceData[] wLst { get; set; }

        public class PreferenceData {
            [JsonProperty("preferenceCd")]
            public string wPreferenceCd { get; set; }

            [JsonProperty("value")]
            public string wValue { get; set; }
        }
    }
}