using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class SharePostRt : BaseRt {
        [JsonProperty(PropertyName = "postId")]
        public int? pPostId { get; set; }
    }

    public class SharePostRp {
    }

    public class ShareAgentPostRt {
        [JsonProperty(PropertyName = "countryDialingCd")]
        public string CountryDialingCd { get; set; }

        [JsonProperty(PropertyName = "phoneNo")]
        public string PhoneNo { get; set; }

        [JsonProperty(PropertyName = "postId")]
        public int? PostId { get; set; }
    }

    public class ShareAgentPostRp : BaseReponseModel {
    }

}