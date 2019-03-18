using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetCustomQueryLstByTargetGroup_ShareRt : BaseListRt {
        [DataMember]
        public string pQueryCategory { get; set; }

        [DataMember]
        public string pTargetGroupTable { get; set; }

        [DataMember]
        public long? pTargetGroupTableRid { get; set; }
    }
}
