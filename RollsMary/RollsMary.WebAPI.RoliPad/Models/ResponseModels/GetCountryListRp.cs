using Newtonsoft.Json;
using RollsMary.Share.Helper;
using RollsMary.WebAPI.RoliPad.DataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.RoliPad.Models.ResponseModels {
    public class GetCountryListRp : WsMsg {

        [JsonProperty(PropertyName = "mCountryList")]
        public List<RoliPad_GetCountryListResult> wLst { get; set; }

        [JsonProperty(PropertyName = "CountryItemList")]
        public List<CountryModel> wItemLst { get; set; }

        public GetCountryListRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            this.wLst = new List<RoliPad_GetCountryListResult>();
            this.wItemLst = new List<CountryModel>();
        }

        public class CountryModel {
            [JsonProperty(PropertyName = "RowID")]
            public long RowID { get; set; }

            [JsonProperty(PropertyName = "wCode")]
            public string wCode { get; set; }

            [JsonProperty(PropertyName = "wTitle")]
            public string wTitle { get; set; }

            [JsonProperty(PropertyName = "wTitle_Eng")]
            public string wTitle_Eng { get; set; }

            [JsonProperty(PropertyName = "wLevel")]
            public int wLevel { get; set; }
        }
    }
}