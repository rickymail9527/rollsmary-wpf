using Newtonsoft.Json;
using Newtonsoft.Json.Converters;
using System;

namespace RollsMary.WebAPI.SUN.Models.ApiSUNCRM {
    public class SUNCRMApiResponseBase {
        [JsonProperty(PropertyName = "wMsgNo")]
        public int wCode { get; set; }

        [JsonProperty(PropertyName = "wSuccess")]
        public bool wSuccess { get; set; }

        [JsonProperty(PropertyName = "wMsg")]
        public string wMessage { get; set; }
    }

    public class ResultDataModel {
        [JsonProperty("rowid")]
        public long RowID { get; set; }
    }

    public class DateTimeConverter : DateTimeConverterBase {
        private IsoDateTimeConverter dtConverter;

        public DateTimeConverter(string pDateTimeFormat) {
            dtConverter = new IsoDateTimeConverter { DateTimeFormat = pDateTimeFormat };
        }

        public override object ReadJson(JsonReader reader, Type objectType, object existingValue, JsonSerializer serializer) {
            return dtConverter.ReadJson(reader, objectType, existingValue, serializer);
        }

        public override void WriteJson(JsonWriter writer, object value, JsonSerializer serializer) {
            dtConverter.WriteJson(writer, value, serializer);
        }
    }
}