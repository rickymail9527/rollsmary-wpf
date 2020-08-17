using Newtonsoft.Json;
using RollsMary.Share.Models;

namespace RollsMary.WebAPI.SUN.Models.ResponseModels.SUNPOS {
    public class SUNPOS_GetAgentQRCodeStrRp : SUNPOS_BaseModel {
        [JsonProperty(PropertyName = "qr_string")]
        public string wQRString { get; set; }
    }
}