using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetCustWinLossTranOnBoardRp : BaseRp {
        [DataMember]
        public int wRecordCount;
    }
}