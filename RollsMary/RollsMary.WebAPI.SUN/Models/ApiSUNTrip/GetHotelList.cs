using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiSUNTrip {
    public class GetHotelListRp : SUNTripResponseBase {
        [JsonProperty("result")]
        public HotelModel[] wHotelLst { get; set; }

        public class HotelModel {
            [JsonProperty("hotelRid")]
            public long RowID { get; set; }

            [JsonProperty("region")]
            public string wRegion { get; set; }

            [JsonProperty("needDocumentPhoto")]
            public char wNeedDocumentPhoto { get; set; }

            [JsonProperty("hotelName")]
            public NameModel wHotelName { get; set; }

            [JsonProperty("takeKeyFrom")]
            public NameModel wTakeKeyFrom { get; set; }
        }

        public class NameModel {
            [JsonProperty("code")]
            public string wCode { get; set; }

            [JsonProperty("zh_tw")]
            public string wCName { get; set; }

            [JsonProperty("en")]
            public string wEName { get; set; }
        }
    }
}