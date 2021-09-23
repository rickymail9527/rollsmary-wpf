using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetCompanyListRt : BaseRt {
        [JsonProperty(PropertyName = "location")]
        public string pLocation { get; set; }

        [JsonProperty(PropertyName = "language")]
        public string pLang { get; set; }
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

        [JsonProperty(PropertyName = "isForGeneral")]
        public bool? wIsForGeneral { get; set; }

        [JsonProperty(PropertyName = "isForSMS")]
        public bool? wIsForSMS { get; set; }


    }
}