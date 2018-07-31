using Newtonsoft.Json;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class CreditReportEnquiryRt : BaseRt {

        [DataMember]
        [JsonProperty(PropertyName = "ReportType")]
        public string pReportType { get; set; }
        [DataMember]
        [JsonProperty(PropertyName = "Name")]
        public string pName { get; set; }
        [DataMember]
        [JsonProperty(PropertyName = "IdNo")]
        public string pIdNo { get; set; }
        [DataMember]
        [JsonProperty(PropertyName = "Province")]
        public string pProvince { get; set; }
        [DataMember]
        [JsonProperty(PropertyName = "City")]
        public string pCity { get; set; }
        [DataMember]
        [JsonProperty(PropertyName = "RequestRid")]
        public string pRequestRid { get; set; }
        [DataMember]
        [JsonProperty(PropertyName = "RequestUser")]
        public string pRequestUser { get; set; }
        [DataMember]
        [JsonProperty(PropertyName = "RequestDept")]
        public string pRequestDept { get; set; }



    }
}