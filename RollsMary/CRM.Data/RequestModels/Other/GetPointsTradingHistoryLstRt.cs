
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class GetPointsTradingHistoryLstRt : BaseListRt {
        [DataMember]
        public long? pPointsTradingRid { get; set; }
        [DataMember]
        public string pLangCd { get; set; }
        [DataMember]
        public char pStatus { get; set; }
        [DataMember]
        public int? pPageSize { get; set; } 
        [DataMember]
        public int? pPageNum { get; set; }        
    }
}
