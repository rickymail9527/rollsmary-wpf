using Newtonsoft.Json;
namespace RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice {
    [JsonObject]
    public class GetNonStandardLossNoticeListItemAgentLabel {
        [JsonProperty("title")]
        public string Title { get; set; }
        [JsonProperty("fontColor")]
        public string FontColor { get; set; }
        [JsonProperty("backgroundColor")]
        public string BackgroundColor { get; set; }
    }
}