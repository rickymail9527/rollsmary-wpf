using Newtonsoft.Json;
using System;


namespace RollsMary.WebAPI.SUN.Models.ApiSUN.RequestModels
{
    public class GetCreditControlNoticeAndApproverLst_ByRowIDRt
    {
        [JsonProperty("rowID")]
        public long? RowID { get; set; }
        [JsonProperty("usrRID")]
        public long UsrRID { get; set; }
    }
}