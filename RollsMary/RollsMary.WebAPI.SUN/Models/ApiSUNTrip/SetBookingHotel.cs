using Newtonsoft.Json;
using System;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiSUNTrip {
    [JsonObject]
    [Serializable]
    [XmlRoot("Hotel")]
    public class SetBookingHotelRt {
        [JsonProperty("hotelRid")]
        [XmlAttribute]
        public long wHotelRID { get; set; }

        [JsonProperty("agentCodeIn")]
        [XmlAttribute]
        public string wAgentCodeIn { get; set; }

        [JsonProperty("paymentMethod")]
        [XmlAttribute]
        public string wPaymentMethod { get; set; }

        [JsonProperty("checkInDate")]
        [XmlAttribute]
        public string wCheckInDate { get; set; }

        [JsonProperty("checkOutDate")]
        [XmlAttribute]
        public string wCheckOutDate { get; set; }

        [JsonProperty("bedType")]
        [XmlAttribute]
        public string wBedType { get; set; }

        [JsonProperty("room")]
        [XmlElement("Room")]
        public RoomModel[] RoomLst { get; set; }

        public class RoomModel {
            [JsonProperty("roomRid")]
            [XmlAttribute]
            public long wRoomRID { get; set; }

            [JsonProperty("checkInDate")]
            [XmlAttribute]
            public string wCheckInDate { get; set; }

            [JsonProperty("checkOutDate")]
            [XmlAttribute]
            public string wCheckOutDate { get; set; }

            [JsonProperty("currency")]
            [XmlAttribute]
            public string wCurrCode { get; set; }

            [JsonProperty("totalAmount")]
            [XmlAttribute]
            public double wTotalAmount { get; set; }

            [JsonProperty("needBreakfastFlag")]
            [XmlAttribute]
            public string wNeedBreakfast { get; set; }

            [JsonProperty("totalBreakfastCharge")]
            [XmlAttribute]
            public double wBreakfastAmt { get; set; }

            [JsonProperty("needExtraBedFlag")]
            [XmlAttribute]
            public string wNeedExtraBed { get; set; }

            [JsonProperty("totalExtraBedCharge")]
            [XmlAttribute]
            public double wExtrBedAmt { get; set; }

            [JsonProperty("bedType")]
            [XmlAttribute]
            public string wBedType { get; set; }

            [JsonProperty("allowSmoking")]
            [XmlAttribute]
            public string wAllowSmoking { get; set; }

            [JsonProperty("allowRoomExpense")]
            [XmlAttribute]
            public string wAllowRoomExp { get; set; }

            [JsonProperty("getRoomKey")]
            [XmlAttribute]
            public string wGetKeyMethod { get; set; }
        }
    }

    [JsonObject]
    public class SetBookingHotelRp : SUNTripResponseBase {
        [JsonProperty("result")]
        public SetBookingHotelResult Result { get; set; }
    }

    public class SetBookingHotelResult {
        [JsonProperty("hotelBookingRid")]
        public long RowID { get; set; }

        [JsonProperty("hotelBookingNo")]
        public string wRefNo { get; set; }

        [JsonProperty("room")]
        public RoomModel[] RoomLst { get; set; }

        public class RoomModel {
            [JsonProperty("roomBookingRid")]
            public long RowID { get; set; }

            [JsonProperty("roomBookingNo")]
            public string wRefNo { get; set; }

            [JsonProperty("password")]
            public string wGetKeyPwd { get; set; }
        }
    }
}