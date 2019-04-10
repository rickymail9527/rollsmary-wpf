using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    [DataContract]
    public class GetGlVouDtl_ByVouIDRt : BaseListRt {
        [DataMember]
        public int pVouID { get; set; }
    }
}
