using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    [DataContract]
   public class GetAccountingIncomeRt : BaseListRt {
        [DataMember]
        public string pLocationGrp { get; set; }
        [DataMember]
        public string pGroup { get; set; }
        [DataMember]
        public string pYearMth { get; set; }
        [DataMember]
        public char pStatus { get; set; }
        [DataMember]
        public char pIsReport { get; set; }
    }
}
