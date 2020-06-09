using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetCustomQueryFilterLst_ShareRt : BaseRt {
        [DataMember]
        public long pCustomQueryRid { get; set; }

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
