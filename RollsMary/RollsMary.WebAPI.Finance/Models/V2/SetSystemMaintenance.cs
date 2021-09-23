using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2
{
    public class SetSystemMaintenanceRt
    {
        [JsonProperty(PropertyName = "isMaintenance")]
        public bool? pIsMaintenance { get; set; }

        [JsonProperty(PropertyName = "data")]
        public string pData { get; set; }
    }

    public class SetSystemMaintenanceRp
    {
    }
}