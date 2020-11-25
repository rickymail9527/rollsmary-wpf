using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetImageByKeyRt {
        [JsonProperty(PropertyName = "imageKey")]
        public long pImageKey { get; set; }

    }

    public class GetImageByKeyRp {

        [JsonProperty(PropertyName = "image")]
        public System.Data.Linq.Binary FileData { get; set; }

    }
}