using Newtonsoft.Json;
using Newtonsoft.Json.Converters;
using System;

namespace RollsMary.WebAPI.SUN.Models.ApiSUNTrip {
    public class SUNTripResponseBase {
        [JsonProperty(PropertyName = "code")]
        public int wCode { get; set; }

        [JsonProperty(PropertyName = "message")]
        public string wMessage { get; set; }
    }

    public class ResultDataModel {
        [JsonProperty("rowid")]
        public long RowID { get; set; }
    }

    public class DateTimeConverter : IsoDateTimeConverter {
        private IsoDateTimeConverter dtConverter;

        public DateTimeConverter(string pDateTimeFormat) {
            dtConverter = new IsoDateTimeConverter { DateTimeFormat = pDateTimeFormat };
        }

        public override object ReadJson(JsonReader reader, Type objectType, object existingValue, JsonSerializer serializer) {
            return base.ReadJson(reader, objectType, existingValue, serializer);
        }

        public override void WriteJson(JsonWriter writer, object value, JsonSerializer serializer) {
            dtConverter.WriteJson(writer, value, serializer);
        }
    }
}