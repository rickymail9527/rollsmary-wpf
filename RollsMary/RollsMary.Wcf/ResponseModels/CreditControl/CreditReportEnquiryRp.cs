using Newtonsoft.Json;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class CreditReportEnquiryRp : BaseListRp  {

        [DataMember]
        [JsonProperty(PropertyName = "Data")]
        public CreditReportEnquiryData pData { get; set; }
    }

    public class CreditReportEnquiryData  {

        [DataMember]
        [JsonProperty(PropertyName = "MsgNo")]
        public int pMsgNo { get; set; }
        [DataMember]
        [JsonProperty(PropertyName = "Msg")]
        public string pMsg { get; set; }
        [DataMember]
        [JsonProperty(PropertyName = "LyncsonRid")]
        public long pLyncsonRid { get; set; }
        [DataMember]
        [JsonProperty(PropertyName = "EstReadyDate")]
        public string pEstReadyDate { get; set; }
       
    }


}