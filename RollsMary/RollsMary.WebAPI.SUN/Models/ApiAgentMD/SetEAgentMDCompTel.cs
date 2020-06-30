using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.AgentMD;
using System;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD {
    [Serializable]
    [XmlRoot("Record")]
    [JsonObject]
    [Validator(typeof(SetEAgentMDTelBaseValidator))]
    public class SetEAgentMDCompTel : SetEAgentMDTelBase {
        private const string REC_TYPE_COMP = "COMP";
        [XmlAttribute]
        [JsonIgnore]
        public long RefRID { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public string RecType = REC_TYPE_COMP;
    }
}