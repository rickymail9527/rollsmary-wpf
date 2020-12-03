using Newtonsoft.Json;
using System;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiSUNTrip {
    [JsonObject]
    [Serializable]
    [XmlRoot("Record")]
    public class SetHotelRequestRt {
        [JsonProperty("agentCodeIn")]
        [XmlAttribute]
        public string wAgentCodeIn { get; set; }

        [JsonProperty("hotelRid")]
        [XmlAttribute]
        public long wHotelRID { get; set; }

        [JsonProperty("roomRid")]
        [XmlAttribute]
        public long wRoomRID { get; set; }

        [JsonProperty("bigBedCount")]
        [XmlAttribute]
        public int wBigBedQty { get; set; }

        [JsonProperty("twinBedCount")]
        [XmlAttribute]
        public int wTwinBedQty { get; set; }

        [JsonProperty("setRoomCount")]
        [XmlAttribute]
        public int wSuiteRoom1Qty { get; set; }

        [JsonProperty("setRoomCount2")]
        [XmlAttribute]
        public int wSuiteRoom2Qty { get; set; }

        [JsonProperty("setRoomCount3")]
        [XmlAttribute]
        public int wSuiteRoom3Qty { get; set; }

        [JsonProperty("startDate")]
        [XmlAttribute]
        public string wStartDate { get; set; }

        [JsonProperty("endDate")]
        [XmlAttribute]
        public string wEndDate { get; set; }

        [JsonProperty("remark")]
        [XmlAttribute]
        public string wRemark { get; set; }
    }

    [JsonObject]
    public class SetHotelRequestRp : SUNTripResponseBase {
        [JsonProperty("result")]
        public SetHotelRequestResult Result { get; set; }
    }

    public class SetHotelRequestResult {
        [JsonProperty("rowid")]
        public long RowID { get; set; }

        [JsonProperty("requestNo")]
        public string wRequestNo { get; set; }
    }
}