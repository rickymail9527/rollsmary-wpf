using Newtonsoft.Json;
using System;
using System.Xml.Serialization;

namespace Rollsmary.WebAPI.Route.Models.ApiSUNERP {
    [XmlRoot("Record")]
    [Serializable]
    [JsonObject]
    public class SetTurnoverTranBetHistRt {
        [XmlAttribute]
        [JsonProperty("rowId")]
        public long wImportRID { get; set; }

        [XmlAttribute]
        [JsonProperty("routeSessionId")]
        public string wRouteSessionID { get; set; }

        [XmlAttribute]
        [JsonProperty("tranDatetime")]
        [JsonConverter(typeof(DateTimeConverter), "yyyy-MM-dd HH:mm:ss.fffffff")]
        public DateTime wTranDt { get; set; }

        [XmlAttribute]
        [JsonProperty("betAmount")]
        public decimal wBetAmt { get; set; }

        [XmlAttribute]
        [JsonProperty("result")]
        public string wResult { get; set; }

        [XmlAttribute]
        [JsonProperty("status")]
        public string wStatus { get; set; }
    }

    public class SetTurnoverTranBetHistRp : ApiResponseBase {

    }
}