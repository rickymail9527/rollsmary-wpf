using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Report {
    [DataContract]
    public class GetAccessTokenRp : BaseRp {
        [DataMember]
        public string bToken { get; set; }
    }
}