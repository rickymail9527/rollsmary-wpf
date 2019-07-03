using Newtonsoft.Json;
using System;

namespace RollsMary.Queue.Model.Api.RequestModels {
    public class PokerSyncEventIDRt {
        [JsonProperty(PropertyName = "rxEventRefID")]
        public long PokerTranRID { get; set; }

        [JsonProperty(PropertyName = "eventID")]
        public string PokaiAppRID { get; set; }

        [JsonProperty(PropertyName = "eventGroupID")]
        public string CompetitionRID { get; set; }

        [JsonProperty(PropertyName = "eventDate")]
        public DateTime PokerDate { get; set; }

        [JsonProperty(PropertyName = "timezone")]
        public float timezone { get; set; }

        [JsonProperty(PropertyName = "currency")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "minPlayer")]
        public int MinPlayer { get; set; }

        [JsonProperty(PropertyName = "maxPlayer")]
        public int MaxPlayer { get; set; }

        [JsonProperty(PropertyName = "startedAt")]
        public DateTime StartDT { get; set; }

        [JsonProperty(PropertyName = "rxRoomID")]
        public string CageCodeIn { get; set; }

        [JsonProperty(PropertyName = "rxTableID")]
        public long TableRID { get; set; }

        [JsonProperty(PropertyName = "rxLocation")]
        public string Location { get; set; }

        [JsonProperty(PropertyName = "state")]
        public string state { get; set; }

        [JsonProperty(PropertyName = "posted")]
        public string Posted { get; set; }

        [JsonProperty(PropertyName = "finished")]
        public string finished { get; set; }

    }
}
