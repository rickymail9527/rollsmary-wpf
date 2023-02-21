using Newtonsoft.Json;
using System;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiSUNTrip {
    [JsonObject]
    [Serializable]
    [XmlRoot("Record")]
    public class UpdateHotelRequestRt {
        [JsonProperty("requestNo")]
        [XmlAttribute]
        public string wRequestNo { get; set; }

        [JsonProperty("remark")]
        [XmlAttribute]
        public string wRemark { get; set; }
    }

    [JsonObject]
    public class UpdateHotelRequestRp : SUNTripResponseBase {
        [JsonProperty("result")]
        public UpdateHotelRequestResult Result { get; set; }
    }

    [JsonObject]
    public class UpdateHotelRequestResult {
        [JsonProperty("rowid")]
        public long RowID { get; set; }

        [JsonProperty("requestNo")]
        public string wRequestNo { get; set; }
    }
}