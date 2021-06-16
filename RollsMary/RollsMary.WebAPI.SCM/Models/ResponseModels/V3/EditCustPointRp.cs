using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V3 {
    public class EditCustPointRp {
        private List<EditCustPointDataModel> _EditCustMemebetDataList = new List<EditCustPointDataModel>();
        [JsonProperty(PropertyName = "memberDataList")]
        public List<EditCustPointDataModel> EditCustMemebetDataList { get { return _EditCustMemebetDataList; } set { _EditCustMemebetDataList = value; } }
    }

    public class EditCustPointDataModel {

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