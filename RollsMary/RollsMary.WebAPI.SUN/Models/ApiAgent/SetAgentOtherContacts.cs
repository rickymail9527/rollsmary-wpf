using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Validator.Agent;
using System;

namespace RollsMary.WebAPI.SUN.Models.ApiAgent {
    [Serializable]
    [JsonObject]
    [Validator(typeof(SetAgentOtherContactsValidator))]
    public class SetAgentOtherContacts {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("fullName")]
        public string FullName { get; set; }
        [JsonProperty("tel")]
        public string Tel { get; set; }
        [JsonProperty("countryCode")]
        public string CountryCode { get; set; }
        [JsonProperty("relation")]
        public string Relation { get; set; }
        [JsonProperty("recordStatus")]
        public RecordStatus RecordStatus { get; set; }
    }
}