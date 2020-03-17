using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN.RequestModels {
    public class SetBlackListListRt {

        private List<BlackListListRequesData> _Lst = new List<BlackListListRequesData>();

        [JsonProperty("record")]
        public List<BlackListListRequesData> Lst { get { return _Lst; } set { _Lst = value; } }

    }
    public class BlackListListRequesData {
        [JsonProperty("refRID")]
        public long RefRID { get; set; }

        [JsonProperty("chineseName")]
        public string BlackListName { get; set; }


        [JsonProperty("englishName")]
        public string BlackListTransliterate { get; set; }


        [JsonProperty("nationality")]
        public string Nationality { get; set; }


        [JsonProperty("birthday")]
        public DateTime? BirthDate { get; set; }



        [JsonProperty("idType")]
        public string IDTypeName { get; set; }


        [JsonProperty("idNumber")]
        public string IDNo { get; set; }


        [JsonProperty("expireDate")]
        public string ProhibitEndDate { get; set; }


        [JsonProperty("recordState")]
        public char? RecordState { get; set; }


        [JsonProperty("state")]
        public string RecStatus { get; set; }

        [JsonProperty("remark")]
        public string Remark { get; set; }

        [JsonProperty("imageData")]
        public string ImageData { get; set; }
    }
}