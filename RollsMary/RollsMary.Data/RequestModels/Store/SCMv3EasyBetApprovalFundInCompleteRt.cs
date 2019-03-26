using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {
    [DataContract]
    public class SCMv3EasyBetApprovalFundInCompleteRt : BaseRt {
        [DataMember]
        public long pTelebetTranDtlRowID { get; set; }

        [DataMember]
        public string pUUIDChipB { get; set; }

        [DataMember]
        public long pTelebetWalletTranRID { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }
    }
}
