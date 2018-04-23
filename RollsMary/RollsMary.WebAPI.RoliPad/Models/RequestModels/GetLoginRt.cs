using Newtonsoft.Json;

namespace RollsMary.WebAPI.RoliPad.Models.RequestModels {
    public class GetLoginRt {

        [JsonProperty(PropertyName = "wLoginName")]
        public string pUsrName { get; set; }

        [JsonProperty(PropertyName = "wPwd")]
        public string pPassword { get; set; }

        [JsonProperty(PropertyName = "wCompNo")]
        public int pCompNo { get; set; }
    }


}