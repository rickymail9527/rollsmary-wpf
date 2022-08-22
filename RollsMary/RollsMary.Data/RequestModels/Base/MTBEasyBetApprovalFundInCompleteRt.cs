using RollsMary.Share.Models;
using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class MTBEasyBetApprovalFundInCompleteRt : BaseRt {
        [DataMember]
        public long pTelebetTranDtlRID { get; set; }

        [DataMember]
        public string pUUID { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }
    }
}
