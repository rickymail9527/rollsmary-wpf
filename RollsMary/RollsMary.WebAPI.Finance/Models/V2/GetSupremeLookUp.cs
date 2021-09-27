using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetSupremeLookUpRp {
        private List<GetSupremeLookUpModel> _Lst = new List<GetSupremeLookUpModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetSupremeLookUpModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class GetSupremeLookUpModel {
        [JsonProperty(PropertyName = "recType")]
        public string RecType { get; set; }

        [JsonProperty(PropertyName = "recCode")]
        public string RecCode { get; set; }

        [JsonProperty(PropertyName = "seqNo")]
        public int SeqNo { get; set; }

        [JsonProperty(PropertyName = "title")]
        public string Title { get; set; }
    }

}