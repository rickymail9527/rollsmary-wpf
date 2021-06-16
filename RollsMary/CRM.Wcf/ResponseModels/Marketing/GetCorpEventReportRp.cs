using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetCorpEventReportRp : BaseRp {
        [DataMember]
        public byte[] wData { get; set; }
    }
}