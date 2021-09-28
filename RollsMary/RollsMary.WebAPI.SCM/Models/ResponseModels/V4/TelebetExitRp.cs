using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V4 {
    public class TelebetExitRp {
        private decimal _availCredit = 0;
        [JsonProperty(PropertyName = "availCredit")]
        public decimal AvailCredit { get { return _availCredit; } set { _availCredit = value; } }
    }
}