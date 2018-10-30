using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetContactTranUsrLstRt : BaseListRt {
        [DataMember]
        public long pContactTranRid { get; set; }
        [DataMember]
        public char pStatus { get; set; }

    }
}
