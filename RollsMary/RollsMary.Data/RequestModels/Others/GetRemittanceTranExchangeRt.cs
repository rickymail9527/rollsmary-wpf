using Newtonsoft.Json;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {

    [DataContract]
    public class GetRemittanceTranExchangeRt  {

        [DataMember]
        [JsonProperty(PropertyName = "cageCodeIn")]
        public string pCageCodeIn { get; set; }

        [DataMember]
        [JsonProperty(PropertyName = "fmDT")]
        public DateTime? pFmDT { get; set; }

        [DataMember]
        [JsonProperty(PropertyName = "toDT")]
        public DateTime? pToDT { get; set; }

        [DataMember]
        [JsonProperty(PropertyName = "recStatus")]
        public string pRecStatus { get; set; }

        [DataMember]
        [JsonProperty(PropertyName = "remittanceRecStatus")]
        public int pRemittanceRecStatus { get; set; }

        [DataMember]
        [JsonProperty(PropertyName = "pageSize")]
        public int pageSize { get; set; }

        [DataMember]
        [JsonProperty(PropertyName = "pageNum")]
        public int pageNum { get; set; }


    }
}
