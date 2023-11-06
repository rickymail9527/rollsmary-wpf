using Newtonsoft.Json;
namespace RollsMary.WebAPI.SUN.Models.AgentApplication {
    [JsonObject]
    public class GetAgentApplicationListItemAgentLabel {
        [JsonProperty("title")]
        public string Title { get; set; }
        [JsonProperty("fontColor")]
        public string FontColor { get; set; }
        [JsonProperty("backgroundColor")]
        public string BackgroundColor { get; set; }
    }
}