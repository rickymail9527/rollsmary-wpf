using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetReferrerChipTranDetailRt {
        [JsonProperty(PropertyName = "referrerID")]
        public string pReferrerID { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }
    }

    public class GetReferrerChipTranDetailRp {
        private List<ReferrerChipTranDetailModel> _Lst = new List<ReferrerChipTranDetailModel>();

        [JsonProperty(PropertyName = "referrerCName")]
        public string ReferrerCName { get; set; }

        [JsonProperty(PropertyName = "totBal")]
        public decimal TotalBalance { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<ReferrerChipTranDetailModel> Lst { get { return _Lst; } set { _Lst = value; } }

    }
    public class ReferrerChipTranDetailModel {
        [JsonProperty(PropertyName = "crtTimestamp")]
        public DateTime? CurDateTime { get; set; }

        [JsonProperty(PropertyName = "tranType")]
        public string TranType { get; set; }

        [JsonProperty(PropertyName = "custCName")]
        public string CustCName { get; set; }

        [JsonProperty(PropertyName = "storeType")]
        public string StoreType { get; set; }

        [JsonProperty(PropertyName = "cashChipAmt")]
        public decimal CashChipAmt { get; set; }

        [JsonProperty(PropertyName = "Bal")]
        public decimal Balance { get; set; }

        [JsonProperty(PropertyName = "compCName")]
        public string CompCName { get; set; }
        [JsonProperty(PropertyName = "updByCName")]
        public string UpdByCName { get; set; }
        [JsonProperty(PropertyName = "remark")]
        public string Remark { get; set; }

    }
}
