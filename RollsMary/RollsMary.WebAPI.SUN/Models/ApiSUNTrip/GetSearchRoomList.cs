using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.SUN.Models.ApiSUNTrip {
    public class GetSearchRoomListRt {
        [JsonProperty("hotelRid")]
        public long? pHotelRid { get; set; }

        [JsonProperty("roomCount")]
        public int? pRoomCount { get; set; }

        [JsonProperty("adultCount")]
        public int? pAdultCount { get; set; }

        [JsonProperty("checkInDate")]
        public DateTime? pCheckInDate { get; set; }

        [JsonProperty("checkOutDate")]
        public DateTime? pCheckOutDate { get; set; }
    }

    public class GetSearchRoomListRp : SUNTripResponseBase {
        [JsonProperty("result")]
        public RoomModel[] wHotelRoomLst { get; set; }

        public class RoomModel {
            [JsonProperty("hotelRid")]
            public long wHotelRid { get; set; }

            [JsonProperty("roomRid")]
            public long wHotelRoomRid { get; set; }

            [JsonIgnore]
            public long wAllotmentGroupRid { get; set; }

            [JsonProperty("bedType")]
            public BedTypeModel wBedType { get; set; }

            [JsonProperty("roomShortDescription")]
            public NameModel wShortDescription { get; set; }

            [JsonProperty("roomCDescription")]
            public NameModel wDescription { get; set; }

            [JsonProperty("tnc")]
            public NameModel wUseCondition { get; set; }

            [JsonProperty("refundable")]
            public char wIsRefundable { get; set; }

            [JsonProperty("checkInDate")]
            [JsonConverter(typeof(DateTimeConverter), "yyyy-MM-dd")]
            public DateTime wCheckInDate { get; set; }

            [JsonProperty("checkOutDate")]
            [JsonConverter(typeof(DateTimeConverter), "yyyy-MM-dd")]
            public DateTime wCheckOutDate { get; set; }

            [JsonProperty("currency")]
            public string wCurrencyCode { get; set; }

            [JsonProperty("availableCount")]
            public int wRoomLeft { get; set; }

            [JsonProperty("totalAmount")]
            public decimal wTotalAmt { get; set; }

            [JsonProperty("totalCost")]
            public decimal wTotalCost { get; set; }

            [JsonProperty("extraBedType")]
            public char wCanExtBedType { get; set; }

            [JsonProperty("breakfastType")]
            public string BreakfastType { get; set; }

            [JsonProperty("dailyRates")]
            public DailyModel[] DailyLst { get; set; }
        }

        public class BedTypeModel {
            [JsonProperty("code")]
            public string wCode { get; set; }

            [JsonProperty("zh_tw")]
            public string wCName { get; set; }

            [JsonProperty("en")]
            public string wEName { get; set; }
        }

        public class NameModel {
            [JsonProperty("zh_tw")]
            public string wCName { get; set; }

            [JsonProperty("en")]
            public string wEName { get; set; }
        }

        public class DailyModel {
            [JsonProperty("date")]
            [JsonConverter(typeof(DateTimeConverter), "yyyy-MM-dd")]
            public DateTime wDate { get; set; }

            [JsonProperty("amount")]
            public decimal wPrice { get; set; }

            [JsonProperty("cost")]
            public decimal wCost { get; set; }

            [JsonProperty("breakfastCharge")]
            public decimal wBreakfastPrice { get; set; }

            [JsonProperty("extraBedCharge")]
            public decimal wExtraBedPrice { get; set; }
        }
    }
}