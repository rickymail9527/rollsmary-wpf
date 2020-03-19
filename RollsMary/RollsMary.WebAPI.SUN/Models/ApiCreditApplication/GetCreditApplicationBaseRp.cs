using Newtonsoft.Json;
using Newtonsoft.Json.Converters;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication
{
    public abstract class GetCreditApplicationBaseRp
    {
        public long RowID { get; set; }
        public long? CreditTranRID { get; set; }
        public string RefNo { get; set; }
        public long CreatedBy { get; set; }
        public string CreatedByName { get; set; }

        private CreditApplicationStatus _recStatus;
        [JsonProperty("recStatus")]
        [JsonConverter(typeof(StringEnumConverter))]
        public CreditApplicationStatus RecStatusName
        {
            get
            {
                if (_recStatus == CreditApplicationStatus.UNKNOWN)
                    _recStatus = (CreditApplicationStatus)RecStatus;
                return _recStatus;
            }
        }
        [JsonIgnore]
        public char RecStatus { get; set; }

        private string _creditTypeName;
        [JsonProperty("creditTypeName")]
        public string CreditTypeName
        {
            get
            {
                if (_creditTypeName == null)
                    _creditTypeName = CreditTypeLst.Options.Where(opt => opt.Key.Equals(CreditType)).Select(opt => opt.Title).FirstOrDefault();
                return _creditTypeName;
            }
        }
        [JsonProperty("creditType")]
        public string CreditType { get; set; }
        [JsonProperty("curDateTime")]
        public DateTime CurDateTime { get; set; }
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty("agentCode_Display")]
        public string AgentCode_Display { get; set; }
        [JsonProperty("agentCName")]
        public string AgentCName { get; set; }
        [JsonProperty("agentEName")]
        public string AgentEName { get; set; }
        [JsonProperty("agentNickName")]
        public string AgentNickName { get; set; }
        [JsonProperty("currCode")]
        public string CurrCode { get; set; }
        [JsonProperty("appliedAmt")]
        public decimal AppliedAmt { get; set; }
        [JsonProperty("appliedBy")]
        public long? AppliedBy { get; set; }
        [JsonProperty("appliedByName")]
        public string AppliedByName { get; set; }
        [JsonProperty("appliedDt")]
        public DateTime? AppliedDt { get; set; }
    }
}