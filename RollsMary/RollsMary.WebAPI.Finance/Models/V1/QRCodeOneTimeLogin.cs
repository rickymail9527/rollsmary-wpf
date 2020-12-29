using System;
using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class QRCodeOneTimeLoginRt {
        [JsonProperty(PropertyName = "qrCodeStr")]
        public string pQRCodeStr { get; set; }

        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }


        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

    }

    public class QRCodeContentDataModel {
       
        public string pAgentCodeIn { get; set; }
        public string pDialCode { get; set; }
        public string pTel { get; set; }
        public string pExpireTimeStr { get; set; }

    }



    public class QRCodeOneTimeLoginRp {
        private List<TelLoginModel> _Lst = new List<TelLoginModel>();
        [JsonProperty(PropertyName = "dataList")]
        public List<TelLoginModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }
}