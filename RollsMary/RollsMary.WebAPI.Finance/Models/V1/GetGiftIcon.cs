using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetGiftIconRt {
        [JsonProperty(PropertyName = "giftTicketRID")]
        public long pGiftTicketRID { get; set; }
    }

    public class GetGiftIconRp {
        [JsonProperty(PropertyName = "fileData")]
        public System.Data.Linq.Binary FileData { get; set; }
    }
}