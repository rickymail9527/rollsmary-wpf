using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2
{
    public class GetSystemMaintenanceRt
    {
        [JsonProperty(PropertyName = "langCd")]
        public string pLangCd { get; set; }
    }

    public class GetSystemMaintenanceRp
    {
        [JsonProperty(PropertyName = "isMaintenance")]
        public bool? isMaintenance { get; set; }

        [JsonProperty(PropertyName = "messageText")]
        public string messageText { get; set; }
    }
}