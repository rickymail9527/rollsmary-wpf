using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class BaseRt {
        [JsonProperty(PropertyName = "bAppsId")]
        public string pBaseAppsId { get; set; }

        [JsonProperty(PropertyName = "bDialCode")]
        public string pBaseDialCode { get; set; }

        [JsonProperty(PropertyName = "bTel")]
        public string pBaseTel { get; set; }

        [JsonProperty(PropertyName = "bAppType")]
        public string pBaseAppType { get; set; }


        public BaseRt() {
            this.pBaseAppsId = "";
            this.pBaseDialCode = "";
            this.pBaseTel = "";
            this.pBaseAppType = "";
        }
    }
}