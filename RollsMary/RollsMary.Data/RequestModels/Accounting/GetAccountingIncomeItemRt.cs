using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    [DataContract]
   public class GetAccountingIncomeItemRt : BaseListRt {
        [DataMember]
        public string pLocationGrp { get; set; }
        [DataMember]
        public string pGroup { get; set; }
        [DataMember]
        public string pYearMth { get; set; }
        [DataMember]
        public char pStatus { get; set; }
    }
}
