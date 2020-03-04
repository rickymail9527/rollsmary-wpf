using Newtonsoft.Json;
using System;


namespace RollsMary.WebAPI.SUN.Models.ApiSUN.RequestModels
{
    public class GetCreditFollowSnapshotRt
    {
        [JsonProperty("recDate")]
        public DateTime? RecDate { get; set; }
        [JsonProperty("usrID")]
        public long UsrID { get; set; }
        [JsonProperty("dashBoard")]
        public char DashBoard { get; set; }
    }
}