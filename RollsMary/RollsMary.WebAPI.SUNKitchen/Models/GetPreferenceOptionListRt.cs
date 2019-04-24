using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUNKitchen.Models {
    public class GetPreferenceOptionListRt {
    }

    public class GetPreferenceOptionListRp : ApiResponseBase {
        [JsonProperty("result")]
        public PreferenceOptionData[] wLst { get; set; }
    }

    public class PreferenceOptionData {
        [JsonIgnore]
        public long RowID { get; set; }

        [JsonProperty("preferenceCd")]
        public string wPreferenceCd { get; set; }

        [JsonProperty("parentCd")]
        public string wParentCd { get; set; }

        [JsonProperty("isTextInput")]
        public char wIsTextInput { get; set; }

        [JsonProperty("acceptMultiple")]
        public char wAcceptMultiple { get; set; }

        [JsonProperty("isOthers")]
        public char wIsOthers { get; set; }

        [JsonProperty("cName")]
        public string wCName { get; set; }

        [JsonProperty("eName")]
        public string wEName { get; set; }

        [JsonProperty("seqNo")]
        public int wSeqNo { get; set; }

        [JsonIgnore]
        public int wLevel { get; set; }
    }
}