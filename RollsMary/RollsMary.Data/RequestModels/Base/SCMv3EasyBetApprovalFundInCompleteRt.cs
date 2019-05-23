using RollsMary.Share.Models;
using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class SCMv3EasyBetApprovalFundInCompleteRt : BaseRt {
        [DataMember]
        public long pTelebetTranDtlRID { get; set; }

        [DataMember]
        public string pUUIDChipB { get; set; }

        [DataMember]
        public string pUUIDMarker { get; set; }

        [DataMember]
        public long pTelebetWalletTranRID { get; set; }

        [DataMember]
        public string pIsFundInComplete { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }
    }
}
