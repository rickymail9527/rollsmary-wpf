using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    [DataContract]
    public class GetAccountingConditionRt : BaseListRt {        
        [DataMember]
        public string pQueryType { get; set; }
        [DataMember]
        public string pEffectYearMth { get; set; }
        [DataMember]
        public string pExpiryYearMth { get; set; }
        [DataMember]
        public char pStatus { get; set; }        
    }
}
