using Newtonsoft.Json;
using System.Collections.Generic;
namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 18.10 Get  All CurrList  取得所有地區公司貨幣
    /// </summary>
    public class GetAllCurrListRp : ResponseBaseModel {
        private List<GetAllCurrListDataModel> _data = new List<GetAllCurrListDataModel>();
        [JsonProperty(PropertyName = "data")]
        public List<GetAllCurrListDataModel> Data { get { return _data; } set { _data = value; } }

    }

    public class GetAllCurrListDataModel {
        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { set; get; }

        [JsonProperty(PropertyName = "currCName")]
        public string CurrCName { get; set; }

    }
}