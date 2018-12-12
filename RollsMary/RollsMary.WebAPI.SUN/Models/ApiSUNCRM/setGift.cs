using Newtonsoft.Json;
using System;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiSUNCRM {
    [Serializable]
    [XmlRoot("Record")]
    [JsonObject]
    public class setGiftRt {
        [XmlAttribute]
        [JsonProperty("rowid")]
        public long RowID { get; set; }
        [XmlAttribute]
        [JsonProperty("deptCode")]
        public string wReqDeptCd { get; set; }
        [XmlAttribute]
        [JsonProperty("staffRid")]
        public long wReqStaffRid { get; set; }
        [XmlAttribute]
        [JsonProperty("agentCodeIn")]
        public string wReqAgentCodeIn { get; set; }
        [XmlAttribute]
        [JsonProperty("date")]
        public DateTime wDate { get; set; }
        [XmlAttribute]
        [JsonProperty("recipient")]
        public string wRecipient { get; set; }
        [XmlAttribute]
        [JsonProperty("currency")]
        public string wCurrCode { get; set; }
        [XmlAttribute]
        [JsonProperty("amount")]
        public string wAmount { get; set; }
        [XmlAttribute]
        [JsonProperty("type")]
        public string wType { get; set; }
        [XmlAttribute]
        [JsonProperty("subType")]
        public string wSubType { get; set; }
        [XmlAttribute]
        [JsonProperty("isReceived")]
        public string wIsReceived { get; set; }
        [XmlAttribute]
        [JsonProperty("remark")]
        public string wRemark { get; set; }
        [XmlAttribute]
        [JsonProperty("eventRid")]
        public long wEventCodeRid { get; set; }
        [XmlAttribute]
        [JsonProperty("reasonCode")]
        public string wReasonCd { get; set; }
        [XmlAttribute]
        [JsonProperty("debitCounterRid")]
        public long wDebitCounterRid { get; set; }
        [XmlAttribute]
        [JsonProperty("cost")]
        public decimal wCost { get; set; }
        [XmlAttribute]
        [JsonProperty("status")]
        public string wStatus { get; set; }
        [XmlAttribute]
        [JsonProperty("crtDatetime")]
        public DateTime wCrtDt { get; set; }
        [XmlAttribute]
        [JsonProperty("crtUsrId")]
        public long wCrtBy { get; set; }
        [XmlAttribute]
        [JsonProperty("updDatetime")]
        public DateTime wUpdDt { get; set; }
        [XmlAttribute]
        [JsonProperty("updUsrId")]
        public long wUpdBy { get; set; }
        [XmlAttribute]
        [JsonProperty("recordState")]
        public string wRecordState { get; set; }
    }

    public class setGiftRp : SUNMDApiResponseBase {
        [JsonProperty("result")]
        public GiftModel GiftResult { get; set; }
    }

    public class GiftModel {
        [JsonProperty("rowid")]
        public long RowID { get; set; }
    }
}