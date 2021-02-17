using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class SetPokerAgentLeaveRt {


        [JsonProperty(PropertyName = "event_id")]
        public string PokaiAppRID { get; set; }


        [JsonProperty(PropertyName = "updby")]
        public long UpdBy { get; set; }


        [JsonProperty(PropertyName = "agent_list")]
        public List<agent_list> AgentList { get; set; }

    }




}