using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;
using System;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD {
    [Serializable]
    [XmlRoot("Record")]
    [JsonObject]
    [Validator(typeof(SetEAgentMDOtherInfoValidator))]
    public class SetEAgentMDOtherInfo {
        [XmlAttribute]
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public string AgentCode = string.Empty;
        [XmlAttribute]
        [JsonIgnore]
        public string Category = "OTHERROLLING";
        [XmlAttribute]
        [JsonProperty("seq")]
        public int Seq { get; set; }
        [XmlIgnore]
        [JsonProperty("fromYear")]
        public int FromYear { get; set; }
        [XmlIgnore]
        [JsonProperty("fromMonth")]
        public int FromMonth { get; set; }
        [XmlIgnore]
        [JsonProperty("toYear")]
        public int ToYear { get; set; }
        [XmlIgnore]
        [JsonProperty("toMonth")]
        public int ToMonth { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public DateTime StartDateTime { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public DateTime EndDateTime { get; set; }
        [XmlAttribute]
        [JsonProperty("otherComp")]
        public string OtherComp { get; set; }
        [XmlAttribute]
        [JsonProperty("operateTopAmt")]
        public decimal OperateTopAmt { get; set; }
        [XmlAttribute]
        [JsonProperty("operateAvgAmt")]
        public decimal OperateAvgAmt { get; set; }
        [XmlAttribute]
        [JsonProperty("currCode")]
        public string CurrCode { get; set; }
        [XmlAttribute]
        [JsonProperty("rollingMonthAmt")]
        public decimal RollingMonthAmt { get; set; }
        [XmlAttribute]
        [JsonProperty("detailRemark")]
        public string DetailRemark { get; set; }
        [XmlAttribute]
        [JsonProperty("detailValue")]
        public string DetailValue { get; set; }
        [XmlAttribute]
        [JsonProperty("creditAmt")]
        public decimal CreditAmt { get; set; }
        [XmlAttribute]
        [JsonProperty("outstandingAmt")]
        public decimal OutstandingAmt { get; set; }
        [XmlAttribute]
        [JsonProperty("creditDate")]
        public DateTime CreditDate { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public int CreditDay = 0;
        [XmlAttribute]
        [JsonIgnore]
        public string CreditItem = string.Empty;
        [XmlAttribute]
        [JsonProperty("otherCasino")]
        public string OtherCasino { get; set; }
        [XmlAttribute]
        [JsonProperty("capitalAmt")]
        public decimal CapitalAmt { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public long FollowBy = 0;
        [XmlAttribute]
        [JsonProperty("remark")]
        public string Remark { get; set; }
        [XmlAttribute]
        [JsonProperty("gamblingType")]
        public string GamblingType { get; set; }
        [XmlAttribute]
        [JsonProperty("recordStatus")]
        public RecordStatus RecordState { get; set; }
    }
}