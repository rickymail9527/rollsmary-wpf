using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    [DataContract]
   public class GetFxRateListRt : BaseListRt {
        [DataMember]
        public string pCurrCode { get; set; }
        [DataMember]
        public string pToCurrCode { get; set; }
    }
}
