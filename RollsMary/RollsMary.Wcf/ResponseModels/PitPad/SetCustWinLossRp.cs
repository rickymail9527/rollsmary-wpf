using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class SetCustWinLossRp : BaseRp {
        [DataMember]
        public long wCustWinLossRowID { get; set; }
    }
}