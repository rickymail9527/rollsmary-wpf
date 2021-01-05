using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class SetAgentPrivatePermissionRt {
        [JsonProperty(PropertyName = "countryDialingCd")]
        public string countryDialingCd { get; set; }

        [JsonProperty(PropertyName = "phoneNo")]
        public string phoneNo { get; set; }

        [JsonProperty(PropertyName = "permissions")]
        public List<string> permissions { get; set; }

        //private List<string> _permissions = new List<string>();
        //[JsonProperty(PropertyName = "permissions")]
        //public List<string> Permissions { get { return _permissions; } set { _permissions = value; } }
    }


}