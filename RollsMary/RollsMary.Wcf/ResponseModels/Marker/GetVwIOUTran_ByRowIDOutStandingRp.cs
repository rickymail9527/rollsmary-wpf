using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetVwIOUTran_ByRowIDOutStandingRp : SetBaseRp {
        [DataMember]
        public decimal wResult { get; set; }
        [DataMember]
        public string wBorrower { get; set; }

        [DataMember]
        public string wCustIDNo { get; set; }
    }
}