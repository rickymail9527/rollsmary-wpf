using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;
using System;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    [Serializable]
    [XmlRoot("Record")]
    [JsonObject]
    [Validator(typeof(SetEAgentMDOtherInfoValidator))]
    public class SetEAgentMDOtherInfo
    {
        [XmlAttribute]
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public string wAgentCode = string.Empty;
        [XmlAttribute]
        [JsonIgnore]
        public string wCategory = "OTHERROLLING";
        [XmlAttribute]
        [JsonProperty("seq")]
        public int wSeq { get; set; }
        [XmlIgnore]
        [JsonProperty("fromYear")]
        public int wFromYear { get; set; }
        [XmlIgnore]
        [JsonProperty("fromMonth")]
        public int wFromMonth { get; set; }
        [XmlIgnore]
        [JsonProperty("toYear")]
        public int wToYear { get; set; }
        [XmlIgnore]
        [JsonProperty("toMonth")]
        public int wToMonth { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public DateTime wStartDateTime { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public DateTime wEndDateTime { get; set; }
        [XmlAttribute]
        [JsonProperty("otherComp")]
        public string wOtherComp { get; set; }
        [XmlAttribute]
        [JsonProperty("operateTopAmt")]
        public decimal wOperateTopAmt { get; set; }
        [XmlAttribute]
        [JsonProperty("operateAvgAmt")]
        public decimal wOperateAvgAmt { get; set; }
        [XmlAttribute]
        [JsonProperty("currCode")]
        public string wCurrCode { get; set; }
        [XmlAttribute]
        [JsonProperty("rollingMonthAmt")]
        public decimal wRollingMonthAmt { get; set; }
        [XmlAttribute]
        [JsonProperty("detailRemark")]
        public string wDetailRemark { get; set; }
        [XmlAttribute]
        [JsonProperty("detailValue")]
        public string wDetailValue { get; set; }
        [XmlAttribute]
        [JsonProperty("creditAmt")]
        public decimal wCreditAmt { get; set; }
        [XmlAttribute]
        [JsonProperty("outstandingAmt")]
        public decimal wOutstandingAmt { get; set; }
        [XmlAttribute]
        [JsonProperty("creditDate")]
        public DateTime wCreditDate { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public int wCreditDay = 0;
        [XmlAttribute]
        [JsonIgnore]
        public string wCreditItem = string.Empty;
        [XmlAttribute]
        [JsonProperty("otherCasino")]
        public string wOtherCasino { get; set; }
        [XmlAttribute]
        [JsonProperty("capitalAmt")]
        public decimal wCapitalAmt { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public long wFollowBy = 0;
        [XmlAttribute]
        [JsonProperty("remark")]
        public string wRemark { get; set; }
        [XmlAttribute]
        [JsonProperty("recordStatus")]
        public RecordStatus RecordState { get; set; }
    }
}