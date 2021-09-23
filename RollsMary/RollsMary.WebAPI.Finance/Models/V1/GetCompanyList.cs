using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetCompanyListRt {
        [JsonProperty(PropertyName = "location")]
        public string pLocation { get; set; }

        [JsonProperty(PropertyName = "language")]
        public string pLang { get; set; }

        public GetCompanyListRt() {
            this.pLocation = string.Empty;
            this.pLang = string.Empty;

        }
    }

    public class GetCompanyListRp {
        private List<CompanyListModel> _DataLst = new List<CompanyListModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<CompanyListModel> DataLst { get { return _DataLst; } set { _DataLst = value; } }
    }

    public class CompanyListModel {

        [JsonProperty(PropertyName = "compName")]
        public string wCompName { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int wCompNo { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "location")]
        public string wLocation { get; set; }

        [JsonProperty(PropertyName = "cageName")]
        public string CageName { get; set; }

        [JsonProperty(PropertyName = "cageAddress")]
        public string CageAddress { get; set; }

        [JsonProperty(PropertyName = "cageDesc")]
        public string CageDesc { get; set; }

        [JsonProperty(PropertyName = "currCodeAvailable")]
        public string wCurrCodeAvailable { get; set; }


    }
}