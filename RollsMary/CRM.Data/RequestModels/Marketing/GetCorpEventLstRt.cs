using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetCorpEventLstRt : BaseListRt {     


        [DataMember]
        public string pEventName { get; set; }
        [DataMember]
        public System.DateTime? pDateFrom { get; set; }
        [DataMember]
        public System.DateTime? pDateTo { get; set; }
        [DataMember]
        public string pEventType { get; set; }
        [DataMember]
        public char? pStatus { get; set; }
        [DataMember]
        public string pLangCd { get; set; }
        [DataMember]
        public int? pPageSize { get; set; }
        [DataMember]
        public int? pPageNum { get; set; }
    }

}
