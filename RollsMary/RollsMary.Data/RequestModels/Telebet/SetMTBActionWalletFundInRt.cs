

using System.Runtime.Serialization;
using RollsMary.Share.Models;
namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SetMTBActionWalletFundInRt : BaseRt {
        [DataMember]
        public long pTelebetTranDtlRID { get; set; }
        [DataMember]
        public string pCapitalType { get; set; }
        [DataMember]
        public decimal pAmountChipB { get; set; }
        [DataMember]
        public decimal pAmountMarker { get; set; }
        [DataMember]
        public long pUpdBy { get; set; }
        [DataMember]

        public long? pUpdateUserRid { get; set; }
    }


}
