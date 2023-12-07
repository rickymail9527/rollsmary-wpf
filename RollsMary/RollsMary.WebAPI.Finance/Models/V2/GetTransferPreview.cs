using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetTransferPreviewRt : BaseRt {

        [JsonProperty(PropertyName = "licenseKey")]
        public string pLicenseKey { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "sfAppsSetTransferCentreData")]
        public List<SFAppsSetTransferCentreData> pSFAppsSetTransferCentreData { get; set; }

    }

    public class GetTransferPreviewRp {
        private List<GetTransferPreviewModel> _Lst = new List<GetTransferPreviewModel>();
        [JsonProperty(PropertyName = "dataList")]
        public List<GetTransferPreviewModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class GetTransferPreviewModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "location")]
        public string wLocation { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "amt")]
        public decimal wAmount { get; set; }
    }
}