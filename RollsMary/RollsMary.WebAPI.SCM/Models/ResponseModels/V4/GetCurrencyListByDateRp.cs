using System.Collections.Generic;
using Newtonsoft.Json;
namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V4 {


    public class GetCurrFxRateListRp {

        private List<GetCurrFxRateListData> _Lst = new List<GetCurrFxRateListData>();
        [JsonProperty(PropertyName = "dataList")]
        public List<GetCurrFxRateListData> Lst { get { return _Lst; } set { _Lst = value; } }
    }


    public class GetCurrFxRateListData {
        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "toCurrCode")]
        public string ToCurrCode { get; set; }

        [JsonProperty(PropertyName = "fxRate")]
        public decimal FxRate { get; set; }

        [JsonProperty(PropertyName = "fxRateDivide")]
        public decimal FxRateDivide { get; set; }
    }





}
