using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetNameCardLstRt : BaseListRt {
        [DataMember]
        public string pRefTable { get; set; }
        [DataMember]
        public long pRefRid { get; set; }
        [DataMember]
        public char? pStatus { get; set; }
        [DataMember]
        public string pLangCd { get; set; }
        [DataMember]
        public int? pPageNum { get; set; }
        [DataMember]
        public int? pPageSize { get; set; }
    }
}
