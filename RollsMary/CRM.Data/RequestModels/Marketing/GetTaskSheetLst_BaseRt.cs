using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetTaskSheetLst_BaseRt : BaseListRt {
        [DataMember]
        public string pRelatedType { get; set; } = "";
        [DataMember]
        public long pRelatedRid { get; set; } = -1;
        [DataMember]
        public char pStatus { get; set; } = ' ';
        [DataMember]
        public string pRelateAgentCodeIn { get; set; } = "";
    }
}
