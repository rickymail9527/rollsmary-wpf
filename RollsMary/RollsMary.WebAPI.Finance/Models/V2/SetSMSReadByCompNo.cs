using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class SetSMSReadByCompNoRt : BaseRt {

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