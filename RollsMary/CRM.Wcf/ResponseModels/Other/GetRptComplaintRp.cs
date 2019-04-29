using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {
    [DataContract]
    public class GetRptComplaintRp : BaseRp {
        [DataMember]
        public byte[] wData { get; set; }
    }
}