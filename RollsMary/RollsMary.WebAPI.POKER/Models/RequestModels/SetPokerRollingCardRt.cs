using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class SetPokerRollingCardRt {


        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "main_comp_no")]
        public int? MainCompNo { get; set; }

        [JsonProperty(PropertyName = "cage_code_in")]
        public string CageCodeIn { get; set; }

        [JsonProperty(PropertyName = "comp_no")]
        public int? CompNo { get; set; }

        [JsonProperty(PropertyName = "upd_by")]
        public long? UpdBy { get; set; }

    }




}