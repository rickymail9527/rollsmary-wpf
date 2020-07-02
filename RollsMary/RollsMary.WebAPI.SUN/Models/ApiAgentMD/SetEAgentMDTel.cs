using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.AgentMD;
using System;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD {
    [Serializable]
    [XmlRoot("Record")]
    [JsonObject]
    [Validator(typeof(SetEAgentMDTelValidator))]
    public class SetEAgentMDTel : SetEAgentMDTelBase {
        [XmlAttribute]
        [JsonProperty("refRID")]
        public long RefRID { get; set; }
        [XmlAttribute]
        [JsonProperty("recType")]
        public string RecType { get; set; }
    }
}