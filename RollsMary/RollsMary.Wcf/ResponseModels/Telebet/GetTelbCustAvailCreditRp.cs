using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelbCustAvailCreditRp : BaseRp {
        [DataMember]
        public decimal wTelbAvailCredit { get; set; }
    }
}