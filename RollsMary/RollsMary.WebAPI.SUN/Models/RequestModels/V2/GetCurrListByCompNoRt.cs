using Newtonsoft.Json;
namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.9 Get CurrList ByCompNo 取得地區公司
    /// </summary>
    public class GetCurrListByCompNoRt {
        [JsonProperty(PropertyName = "compNo")]
        public int CompNo { get; set; }
    }
}