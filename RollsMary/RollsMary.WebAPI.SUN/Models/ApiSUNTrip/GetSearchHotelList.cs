using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.SUN.Models.ApiSUNTrip {
    public class GetSearchHotelListRt {
        [JsonProperty("region")]
        public string pRegion { get; set; }

        [JsonProperty("roomCount")]
        public int? pRoomCount { get; set; }

        [JsonProperty("adultCount")]
        public int? pAdultCount { get; set; }

        [JsonProperty("checkInDate")]
        public DateTime? pCheckInDate { get; set; }

        [JsonProperty("checkOutDate")]
        public DateTime? pCheckOutDate { get; set; }
    }

    public class GetSearchHotelListRp : SUNTripResponseBase {
        [JsonProperty("result")]
        public HotelModel[] wHotelLst { get; set; }

        public class HotelModel {
            [JsonProperty("hotelRid")]
            public long wHotelRid { get; set; }
        }
    }
}