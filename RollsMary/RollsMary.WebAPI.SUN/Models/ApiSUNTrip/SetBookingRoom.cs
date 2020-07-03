using Newtonsoft.Json;
using System;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiSUNTrip {
    [XmlRoot("BookingRoom")]
    public class SetBookingRoomRt {
        [XmlAttribute]
        [JsonProperty("suntripNo")]
        public string wSunTripNo { get; set; }

        [XmlAttribute]
        [JsonProperty("agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [XmlAttribute]
        [JsonProperty("hotelRid")]
        public long wHotelRid { get; set; }

        [XmlAttribute]
        [JsonProperty("roomRid")]
        public long wRoomRid { get; set; }

        [XmlAttribute]
        [JsonProperty("checkInDate")]
        public DateTime wCheckInDate { get; set; }

        [XmlAttribute]
        [JsonProperty("checkoutDate")]
        public DateTime wCheckOutDate { get; set; }

        [XmlAttribute]
        [JsonProperty("username")]
        public string wUsrName { get; set; }

        [XmlAttribute]
        [JsonProperty("roomCount")]
        public int wRoomCount { get; set; }

        [XmlAttribute]
        [JsonProperty("adultCount")]
        public int wAdultCount { get; set; }

        [XmlAttribute]
        [JsonProperty("needBreakfast")]
        public string wNeedBreakfast { get; set; }

        [XmlAttribute]
        [JsonProperty("needExtraBed")]
        public string wNeedExtraBed { get; set; }

        [XmlAttribute]
        [JsonProperty("needSmoking")]
        public string wNeedSmoking { get; set; }

        [XmlAttribute]
        [JsonProperty("needRoomExpense")]
        public string wNeedRoomExpense { get; set; }

        [XmlAttribute]
        [JsonProperty("getKeyMethod")]
        public string wGetKeyMethod { get; set; }

        [XmlAttribute]
        [JsonProperty("bedType")]
        public string wBedType { get; set; }
    }

    public class SetBookingRoomRp : SUNTripResponseBase {
        [JsonProperty("result")]
        public SetBookingRoomResult Result { get; set; }
    }

    public class SetBookingRoomResult {
        [JsonProperty("hotelBookingRid")]
        public long BookingHotelRid { get; set; }
    }
}