using Newtonsoft.Json;


namespace RollsMary.WebAPI.Finance.Models.V1
{
    public class LogoutAgentTelRt
    {
        [JsonProperty(PropertyName = "rowID")]
        public long pRowID { get; set; }

        [JsonProperty(PropertyName = "actionCd")]
        public string pActionCode { get; set; }
    }

    public class LogoutAgentTelRp
    {
    }
}
