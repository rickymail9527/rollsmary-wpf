using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    [DataContract]
    public class GetVouDtlRt : BaseListRt {
        [DataMember]
        public int pVouId { get; set; } 
    }
}
