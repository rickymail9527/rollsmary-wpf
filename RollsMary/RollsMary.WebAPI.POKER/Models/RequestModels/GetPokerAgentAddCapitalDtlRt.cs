using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class GetPokerAgentAddCapitalDtlRt {

        [JsonProperty(PropertyName = "poker_agent_roll_rid")]
        public long? PokerAgentRollRID { get; set; }

    }
}