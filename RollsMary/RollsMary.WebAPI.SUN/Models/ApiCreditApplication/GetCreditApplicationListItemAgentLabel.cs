using Newtonsoft.Json;
namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication
{
    [JsonObject]
    public class GetCreditApplicationListItemAgentLabel
    {
        [JsonProperty("title")]
        public string Title { get; set; }
        [JsonProperty("fontColor")]
        public string FontColor { get; set; }
        [JsonProperty("backgroundColor")]
        public string BackgroundColor { get; set; }
    }
}