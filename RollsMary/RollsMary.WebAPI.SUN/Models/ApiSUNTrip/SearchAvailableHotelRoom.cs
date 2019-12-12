using Newtonsoft.Json;
using System;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiSUNTrip {
    [JsonObject]
    [Serializable]
    [XmlRoot("Filter")]
    public class SearchAvailableHotelRoomRt {
        [JsonProperty("adultCount")]
        [XmlAttribute]
        public int pAdultCount { get; set; }

        [JsonProperty("roomCount")]
        [XmlAttribute]
        public int pRoomCount { get; set; }

        [JsonProperty("checkInDate")]
        [XmlAttribute]
        public string pCheckInDate { get; set; }

        [JsonProperty("checkOutDate")]
        [XmlAttribute]
        public string pCheckOutDate { get; set; }

        [JsonProperty("region")]
        [XmlAttribute]
        public string pRegion { get; set; }

        [JsonProperty("hotelRid")]
        [XmlAttribute]
        public long pHotelRid { get; set; }
    }

    [JsonObject]
    public class SearchAvailableHotelRoomRp : SUNTripResponseBase {
        [JsonProperty("result")]
        [XmlArray("HotelLst"), XmlArrayItem("Hotel")]
        public HotelModel[] HotelLst { get; set; }

        public class HotelModel {
            [JsonProperty("hotelRid")]
            [XmlAttribute]
            public long RowID { get; set; }

            [JsonProperty("room")]
            [XmlArray("RoomLst"), XmlArrayItem("Room")]
            public RoomModel[] wRoomLst { get; set; }
        }

        public class RoomModel {
            [JsonProperty("roomRid")]
            [XmlAttribute]
            public long RowID { get; set; }

            [JsonProperty("date")]
            [XmlAnyAttribute]
            public string BookedDate { get; set; }

            [JsonProperty("isAvailable")]
            [XmlAttribute]
            public string wIsEnabled { get; set; }
        }
    }
}