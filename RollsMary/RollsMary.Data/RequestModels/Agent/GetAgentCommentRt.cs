using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetAgentCommentRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pType { get; set; }
        [DataMember]
        public string pLangCode { get; set; }
        [DataMember]
        public DateTime pDateFrom { get; set; }
        [DataMember]
        public DateTime pDateTo { get; set; }
        [DataMember]
        public string pLocation { get; set; }
        [DataMember]
        public int pCompNo { get; set; }
    }
}
