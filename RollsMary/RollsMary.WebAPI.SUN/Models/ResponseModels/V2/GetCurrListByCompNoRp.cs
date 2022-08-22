using Newtonsoft.Json;
using System.Collections.Generic;
namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 18.9 Get  CurrList ByCompNo 取得地區公司
    /// </summary>
    public class GetCurrListByCompNoRp : ResponseBaseModel {
        private List<GetCurrListByCompNoDataModel> _data = new List<GetCurrListByCompNoDataModel>();
        [JsonProperty(PropertyName = "data")]
        public List<GetCurrListByCompNoDataModel> Data { get { return _data; } set { _data = value; } }

    }
    public class GetCurrListByCompNoDataModel {
        [JsonProperty(PropertyName = "compNo")]
        public int CompNo { get; set; }

       [JsonProperty(PropertyName = "compCName")]
        public string wCompCName { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "currCName")]
        public string CurrCName { get; set; }
    }
}