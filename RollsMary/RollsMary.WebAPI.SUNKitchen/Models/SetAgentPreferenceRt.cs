using Newtonsoft.Json;
using System;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUNKitchen.Models {
    public class SetAgentPreferenceRt {
        [JsonProperty("type")]
        public string pRelateTable { get; set; }

        [JsonProperty("relateRid")]
        public long pRelateRid { get; set; }

        [JsonProperty("updBy")]
        public long pUpdBy { get; set; }

        [JsonProperty("preference")]
        public PreferenceData[] wPreferenceLst { get; set; }

        [XmlRoot("Record")]
        [Serializable]
        [JsonObject]
        public class PreferenceData {
            [XmlAttribute]
            [JsonProperty("preferenceCd")]
            public string wPreferenceCd { get; set; }

            [XmlAttribute]
            [JsonProperty("value")]
            public string wValue { get; set; }
        }
    }

    public class SetAgentPreferenceRp : ApiResponseBase {

    }
}