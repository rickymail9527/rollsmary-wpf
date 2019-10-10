using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V3 {
    public class GetCustSummaryByUpLvlCustRp {
        private List<CustSummaryByUpLvlCustData> _Lst = new List<CustSummaryByUpLvlCustData>();
        [JsonProperty(PropertyName = "dataList")]
        public List<CustSummaryByUpLvlCustData> Lst { get { return _Lst; } set { _Lst = value; } }

        [JsonProperty(PropertyName = "telbPointAmt")]
        public decimal AmountPoint { get; set; }

        [JsonProperty(PropertyName = "telbV2RequestPointAmt")]
        public decimal AmountV2RequestPoint { get; set; }

        [JsonProperty(PropertyName = "telbWinLossAmt")]
        public decimal AmountWinLoss { get; set; }

        [JsonProperty(PropertyName = "telbGameOpAmt")]
        public decimal AmountGameOp { get; set; }

        [JsonProperty(PropertyName = "availCredit")]
        public decimal AvailCredit { get; set; }

        [JsonProperty(PropertyName = "telbCustWallet")]
        public decimal TelbCustWallet { get; set; }

        [JsonProperty(PropertyName = "totRecCount")]
        public long TotRec { get; set; }

    }

    public class CustSummaryByUpLvlCustData {
        [JsonProperty(PropertyName = "customerRid")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentLoginId")]
        public string AgentCode_Old { get; set; }

        [JsonProperty(PropertyName = "telbCustomerId")]
        public string TelbCustomerID { get; set; }

        [JsonProperty(PropertyName = "telbCustomerNumId")]
        public string TelbCustomerNumID { get; set; }

        [JsonProperty(PropertyName = "custTelSMS")]
        public string TelbSMS { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string TelbCurrCode { get; set; }

        [JsonProperty(PropertyName = "custCName")]
        public string CustCName { get; set; }

        [JsonProperty(PropertyName = "status")]
        public char SysStatus { get; set; }

        [JsonProperty(PropertyName = "telbPointAmt")]
        public decimal AmountPoint { get; set; }

        [JsonProperty(PropertyName = "telbV2RequestPointAmt")]
        public decimal AmountV2RequestPoint { get; set; }

        [JsonProperty(PropertyName = "telbWinLossAmt")]
        public decimal AmountWinLoss { get; set; }

        [JsonProperty(PropertyName = "telbGameOpAmt")]
        public decimal AmountGameOp { get; set; }

        [JsonProperty(PropertyName = "availCredit")]
        public decimal TotAmount { get; set; }

        [JsonProperty(PropertyName = "telbCustWallet")]
        public decimal TelbCustWallet { get; set; }

        [JsonProperty(PropertyName = "registerDate")]
        public DateTime CreateDateTime { get; set; }

        [JsonProperty(PropertyName = "telbWrittenLang")]
        public string TelbWrittenLang { get; set; }

        [JsonProperty(PropertyName = "telbNotifyAgent")]
        public string TelbNotifyAgent { get; set; }

        [JsonProperty(PropertyName = "telbCreditType")]
        public string TelbCreditType { get; set; }

        [JsonProperty(PropertyName = "ratio")]
        public decimal TelbBPlayRatio { get; set; }

        [JsonProperty(PropertyName = "gameOpUserId")]
        public string GameOpUserId { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string Remark { get; set; }

        [JsonProperty(PropertyName = "isTelbPremiumAcc")]
        public char IsTelbPremiumAcc { get; set; }

        [JsonProperty(PropertyName = "upLvlCustomerRid")]
        public long UpLvlCustomerRid { get; set; }

        [JsonProperty(PropertyName = "upLvlCustomerId")]
        public string UpLvlCustomerID { get; set; }

    }
}