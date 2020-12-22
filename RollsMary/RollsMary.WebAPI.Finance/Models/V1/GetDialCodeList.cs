using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1
{
    public class GetDialCodeListRt { 
    }

    public class GetDialCodeListRp
    {
        private List<GetDialCodeListModel> _Lst = new List<GetDialCodeListModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetDialCodeListModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class GetDialCodeListModel
    {
        [JsonProperty(PropertyName = "dialCode")]
        public string wDialCode { get; set; }

        [JsonProperty(PropertyName = "countryCode")]
        public string wCountryCode { get; set; }

        [JsonProperty(PropertyName = "countryName")]
        public string wCName { get; set; }
    }
}
