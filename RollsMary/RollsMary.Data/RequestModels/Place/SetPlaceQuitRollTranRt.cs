using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class SetPlaceQuitRollTranRt : BaseRt {

        [DataMember]
        public System.Nullable<int> pMainCompNo { get; set; }

        [DataMember]
        public System.Nullable<int> pCompNo { get; set; }

        [DataMember]
        public string pRollTranTranNo { get; set; }

        [DataMember]
        public System.Nullable<decimal> pCustWinLoss { get; set; }

        [DataMember]
        public System.Nullable<long> pUpdBy { get; set; }
    }
}