using Newtonsoft.Json;
using RollsMary.Share.Models;

namespace RollsMary.WebAPI.SUN.Models.ResponseModels.SUNPOS {
    public class SUNPOS_GetAgentQRCodeImageRp : SUNPOS_BaseModel {
        [JsonProperty(PropertyName = "qr_code")]
        public byte[] wQRCode { get; set; }
    }
}