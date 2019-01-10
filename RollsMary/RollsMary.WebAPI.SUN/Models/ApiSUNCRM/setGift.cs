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
    }

    public class setGiftRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public ResultDataModel GiftResult { get; set; }
    }

    public class GetEventRt {
        [JsonProperty("startdate")]
        public DateTime? pStartDate { get; set; }

        [JsonProperty("enddate")]
        public DateTime? pEndDate { get; set; }
    }

    public class GetEventRp : SUNCRMApiResponseBase {
        [JsonProperty("event")]
        public EventCodeModel[] wEventLst { get; set; }
    }

    public class EventCodeModel {
        [JsonProperty("eventrowid")]
        public long RowID { get; set; }

        [JsonProperty("eventCode")]
        public string wEventCode { get; set; }

        [JsonProperty("eventName")]
        public string wEventName { get; set; }
    }

    public class GetGiftOptionListRp : SUNCRMApiResponseBase {
        [JsonProperty("debitCounter")]
        public DebitCounterModel[] wDebitCounterLst { get; set; }

        [JsonProperty("category")]
        public GiftTypeModel[] wGiftTypeLst { get; set; }

        [JsonProperty("currency")]
        public GiftCurrencyModel[] wGiftCurrencyLst { get; set; }

        [JsonProperty("reason")]
        public GiftReasonModel[] wGiftReasonLst { get; set; }

        [JsonProperty("department")]
        public GiftDepartmentModel[] wGiftDeptLst { get; set; }
    }

    public class DebitCounterModel {
        [JsonProperty("debitCounterRid")]
        public long RowID { get; set; }

        [JsonProperty("debitCounterCode")]
        public string wCode { get; set; }

        [JsonProperty("debitCounterName")]
        public string wName { get; set; }

        [JsonProperty("sorting")]
        public int wSeqNo { get; set; }
    }

    public class GiftTypeModel {
        [JsonProperty("code")]
        public string wCode { get; set; }

        [JsonProperty("name")]
        public string wTitle { get; set; }

        [JsonProperty("sorting")]
        public int wSeqNo { get; set; }

        [JsonProperty("subCategory")]
        public GiftSubTypeModel[] wGiftSubTypeLst { get; set; }
    }

    public class GiftSubTypeModel {
        [JsonProperty("code")]
        public string wCode { get; set; }

        [JsonProperty("name")]
        public string wTitle { get; set; }

        [JsonProperty("sorting")]
        public int wSeqNo { get; set; }
    }

    public class GiftCurrencyModel {
        [JsonProperty("code")]
        public string wCode { get; set; }

        [JsonProperty("name")]
        public string wTitle { get; set; }

        [JsonProperty("sorting")]
        public int wSeqNo { get; set; }
    }

    public class GiftReasonModel {
        [JsonProperty("code")]
        public string wCode { get; set; }

        [JsonProperty("name")]
        public string wTitle { get; set; }

        [JsonProperty("sorting")]
        public int wSeqNo { get; set; }
    }

    public class GiftDepartmentModel {
        [JsonProperty("code")]
        public string wDeptCd { get; set; }

        [JsonProperty("crmCode")]
        public string wCRMDeptCd { get; set; }

        [JsonProperty("name")]
        public string wDeptName { get; set; }

        [JsonProperty("sorting")]
        public int wSeqNo { get; set; }
    }

    public class GetGiftRt {
        [JsonProperty("agentCodeIn")]
        public string pAgentCodeIn { get; set; }
    }

    public class GetGiftRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public GiftModel[] wGiftLst { get; set; }
    }

    public class GiftModel {
        [JsonProperty("rowid")]
        public long RowID { get; set; }

        [JsonProperty("deptCode")]
        public string wReqDeptCd { get; set; }

        [JsonProperty("staffRid")]
        public long wReqStaffRid { get; set; }

        [JsonProperty("agentCodeIn")]
        public string wReqAgentCodeIn { get; set; }

        [JsonProperty("date")]
        [JsonConverter(typeof(DateTimeConverter), "yyyy-MM-dd")]
        public DateTime wDate { get; set; }

        [JsonProperty("recipient")]
        public string wRecipient { get; set; }

        [JsonProperty("currency")]
        public string wCurrCode { get; set; }

        [JsonProperty("amount")]
        public decimal wAmount { get; set; }

        [JsonProperty("type")]
        public string wType { get; set; }

        [JsonProperty("subType")]
        public string wSubType { get; set; }

        [JsonProperty("isReceived")]
        public char wIsReceived { get; set; }

        [JsonProperty("remark")]
        public string wRemark { get; set; }

        [JsonProperty("eventRid")]
        public long wEventCodeRid { get; set; }

        [JsonProperty("reasonCode")]
        public string wReasonCd { get; set; }

        [JsonProperty("debitCounterRid")]
        public long wDebitCounterRid { get; set; }

        [JsonProperty("cost")]
        public decimal wCost { get; set; }

        [JsonProperty("status")]
        public char wStatus { get; set; }

        [JsonProperty("crtDatetime")]
        [JsonConverter(typeof(DateTimeConverter), "yyyy-MM-dd HH:mm:ss")]
        public DateTime wCrtDt { get; set; }

        [JsonProperty("crtUsrId")]
        public long wCrtBy { get; set; }

        [JsonProperty("updDatetime")]
        [JsonConverter(typeof(DateTimeConverter), "yyyy-MM-dd HH:mm:ss")]
        public DateTime wUpdDt { get; set; }

        [JsonProperty("updUsrId")]
        public long wUpdBy { get; set; }
    }
}