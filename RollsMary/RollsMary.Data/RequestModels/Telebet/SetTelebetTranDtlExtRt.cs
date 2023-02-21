using RollsMary.Share.Models;
using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SetTelebetTranDtlExtRt : BaseRt {
        [DataMember]
        public long pTelebetTranDtlRID { get; set; }
        [DataMember]
        public string pCapitalType { get; set; }
        [DataMember]
        public decimal pRatio { get; set; }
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



