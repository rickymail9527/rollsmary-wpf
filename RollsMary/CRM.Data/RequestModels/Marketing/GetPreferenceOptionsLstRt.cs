using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetPreferenceOptionsLstRt : BaseListRt {
        [DataMember]
        public char? pStatus { get; set; }
        [DataMember]
        public string pPreferenceCd { get; set; }
        [DataMember]
        public string pLangCd { get; set; }
        [DataMember]
        public int? pPageNum { get; set; }
        [DataMember]
        public int? pPageSize { get; set; }
    }
}
