using Newtonsoft.Json;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiSUNTrip {
    [XmlRoot("Record")]
    public class SetRoomBookingRequestChangeStatusRt {
        [XmlAttribute]
        [JsonProperty("requestRid")]
        public long wHotelChangeNo { get; set; }

        [XmlAttribute]
        [JsonProperty("changeStatusTo")]
        public string wHotelChangeStatus { get; set; }
    }

    public class SetRoomBookingRequestChangeStatusRp : SUNTripResponseBase {
        //[JsonProperty("result")]
        //public SetHotelChangeResult Result { get; set; }
    }

    //public class SetHotelChangeResult {
    //    [JsonIgnore]
    //    public long wHotelChangeRid { get; set; }

    //    [JsonProperty("requestRid")]
    //    public long wHotelChangeNo { get; set; }

    //    [JsonProperty("finalStatus")]
    //    public string wHotelChangeStatus { get; set; }
    //}
}