using Newtonsoft.Json;
using System;


namespace RollsMary.WebAPI.SUN.Models.ApiSUN.RequestModels
{
    public class GetCreditFollowSnapshotAgentListRt
    {
        [JsonProperty("recDate")]
        public DateTime? RecDate { get; set; }
        [JsonProperty("usrID")]
        public long UsrID { get; set; }
        [JsonProperty("teamRID")]
        public long TeamRID { get; set; }
    }
}