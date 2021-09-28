using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class SetPokerInsRatioRt {

        [JsonProperty(PropertyName = "poker_ins_rowid")]
        public long PokerInsTranRID { get; set; }


        [JsonProperty(PropertyName = "updby")]
        public long UpdBy { get; set; }


        [JsonProperty(PropertyName = "poker_ins_ratio_list")]
        public List<poker_ins_ratio_list> PokerInsRatioList { get; set; }

    }




}