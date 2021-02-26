using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class SetSMSReadByCompNoRt {

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int pCompNo { get; set; }

        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        public SetSMSReadByCompNoRt() {
            this.pDialCode = string.Empty;
            this.pTel = string.Empty;
            this.pCompNo = 0;
        }


    }



    public class SetSMSReadByCompNoRp {
       
    }
}