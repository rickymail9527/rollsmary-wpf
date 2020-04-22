using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Validator.AgentMD;
using System;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD {
    [Serializable]
    [XmlRoot("Record")]
    [JsonObject]
    [Validator(typeof(SetEAgentMDTelValidator))]
    public class SetEAgentMDTel {
        [XmlAttribute]
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [XmlAttribute]
        [JsonProperty("refRID")]
        public long RefRID { get; set; }
        [XmlAttribute]
        [JsonProperty("recType")]
        public string RecType { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public string DialCode { get; set; }
        [XmlIgnore]
        [JsonProperty("countryCode")]
        public string CountryCode { get; set; }
        [XmlAttribute]
        [JsonProperty("tel")]
        public string Tel { get; set; }
        [XmlAttribute]
        [JsonProperty("seq")]
        public string Seq { get; set; }
        [XmlAttribute]
        [JsonProperty("relation")]
        public string Relation { get; set; }
        [XmlAttribute]
        [JsonProperty("recordStatus")]
        public RecordStatus RecordState { get; set; }
    }
}