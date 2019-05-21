using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetCorpEventGuestLstRt : BaseListRt {        
        [DataMember]
        public long? pCorpEventRid { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pLangCd { get; set; }       
        [DataMember]
        public int? pPageSize { get; set; }
        [DataMember]
        public int? pPageNum { get; set; }
    }

}
