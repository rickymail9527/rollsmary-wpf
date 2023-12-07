using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    [DataContract]
   public class GetAccountingMiscLstByGrpRt : BaseListRt {     
        [DataMember]
        public string pYearMth { get; set; }
        [DataMember]
        public string pGroup { get; set; }
        [DataMember]
        public char pStatus { get; set; }
        [DataMember]
        public int pPageNum { get; set; }
        [DataMember]
        public int pPageSize { get; set; }
    }
}
