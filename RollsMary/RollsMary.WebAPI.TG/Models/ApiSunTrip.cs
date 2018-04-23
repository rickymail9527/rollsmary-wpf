using Newtonsoft.Json;

namespace RollsMary.WebAPI.TG.Models {
    #region Request Models
    public class GetPointBalanceRt {
        [JsonProperty(PropertyName = "wAgentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "Currency")]
        public string pCurrCode { get; set; }
    }
    #endregion

    #region Response models
    public class GetPointBalanceRp : SUNTripApiResponseBase {
        [JsonProperty(PropertyName = "Points")]
        public decimal wPoint { get; set; }
    }
    #endregion

    #region Data Models
    public class SUNTripApiResponseBase {
        [JsonProperty(PropertyName = "wMsgNo")]
        public int wCode { get; set; }

        [JsonProperty(PropertyName = "wSuccess")]
        public bool wSuccess { get; set; }

        [JsonProperty(PropertyName = "wMsg")]
        public string wMessage { get; set; }
    }
    #endregion
}