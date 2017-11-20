using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    [DataContract]
    public class GetVouListRt : BaseListRt {
        [DataMember]
        public int pVouId { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pVouNo { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }
    }
}
