using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    [DataContract]
    public class GetGlVouImageListRt : BaseRt {
        [DataMember]
        public int pVouId { get; set; }

        [DataMember]
        public int pVouDtlId { get; set; }
    }
}
