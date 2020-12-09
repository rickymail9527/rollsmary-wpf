using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class TelForgotPasswordRt {
        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

    }

    public class TelForgotPasswordRp {
        private List<TelLoginModel> _Lst = new List<TelLoginModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<TelLoginModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }
}