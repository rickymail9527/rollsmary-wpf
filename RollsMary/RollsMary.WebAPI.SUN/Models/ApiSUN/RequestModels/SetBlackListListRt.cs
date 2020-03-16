using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN.RequestModels {
    public class SetBlackListListRt {

        private List<BlackListListRequesData> _Lst = new List<BlackListListRequesData>();

        [JsonProperty(PropertyName = "record")]
        public List<BlackListListRequesData> Lst { get { return _Lst; } set { _Lst = value; } }

    }
    public class BlackListListRequesData {
        [JsonProperty(PropertyName = "refRID")]
        public long RefRID { get; set; }

        [JsonProperty(PropertyName = "chineseName")]
        public string BlackListName { get; set; }


        [JsonProperty(PropertyName = "englishName")]
        public string BlackListTransliterate { get; set; }


        [JsonProperty(PropertyName = "nationality")]
        public string Nationality { get; set; }


        [JsonProperty(PropertyName = "birthday")]
        public DateTime? BirthDate { get; set; }



        [JsonProperty(PropertyName = "idType")]
        public string IDTypeName { get; set; }


        [JsonProperty(PropertyName = "idNumber")]
        public string IDNo { get; set; }


        [JsonProperty(PropertyName = "expireDate")]
        public DateTime? ProhibitEndDate { get; set; }


        [JsonProperty(PropertyName = "recordState")]
        public string RecStatus { get; set; }


        [JsonProperty(PropertyName = "state")]
        public string State { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string Remark { get; set; }

        [JsonProperty(PropertyName = "imageData")]
        public string ImageData { get; set; }
    }
}