using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V3 {
    public class GameOperatorFundInOutRp {
        [JsonProperty(PropertyName = "customerRid")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "telbCustomerId")]
        public string TelbCustomerID { get; set; }

        [JsonProperty(PropertyName = "telbCustomerNumId")]
        public string TelbCustomerNumID { get; set; }

        [JsonProperty(PropertyName = "isTelbPremiumAcc")]
        public char IsTelbPremiumAcc { get; set; }

        [JsonProperty(PropertyName = "telbPointAmt")]
        public decimal AmountPoint { get; set; }

        [JsonProperty(PropertyName = "telbWinLossAmt")]
        public decimal AmountWinLoss { get; set; }

        [JsonProperty(PropertyName = "telbGameOpAmt")]
        public decimal AmountGameOp { get; set; }

        [JsonProperty(PropertyName = "availCredit")]
        public decimal AvailCredit { get; set; }

        [JsonProperty(PropertyName = "telbCustWallet")]
        public decimal TelbCustWallet { get; set; }
    }
}