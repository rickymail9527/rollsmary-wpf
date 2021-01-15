using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.IM {
    [DataContract]
    public class GetUnreadMessageCountRp : BaseRp {
        [DataMember]
        public int wCount { get; set; }
    }
}