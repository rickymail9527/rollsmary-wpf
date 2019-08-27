using Newtonsoft.Json;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {

    [DataContract]
    public class GetRptRemittanceTranRt  {

        [DataMember]
        [JsonProperty(PropertyName = "cageCodeIn")]
        public string CageCodeIn { get; set; }

        [DataMember]
        [JsonProperty(PropertyName = "fDate")]
        public DateTime? FmDT { get; set; }

        [DataMember]
        [JsonProperty(PropertyName = "tDate")]
        public DateTime? ToDT { get; set; }
        [DataMember]
        [JsonProperty(PropertyName = "tranType")]
        public string TranType { get; set; }
        [DataMember]
        [JsonProperty(PropertyName = "recStatus")]
        public Int32 RecStatus { get; set; }
        [DataMember]
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [DataMember]
        [JsonProperty(PropertyName = "includeInactiveAccount")]
        public string IncludeInactiveAccount { get; set; }
        [DataMember]
        [JsonProperty(PropertyName = "lineGrp")]
        public string LineGrp { get; set; }



    }
}
