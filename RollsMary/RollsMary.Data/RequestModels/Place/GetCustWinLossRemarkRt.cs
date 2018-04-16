using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class GetCustWinLossRemarkRt : BaseListRt {

        [DataMember]
        public System.Nullable<long> pTranRID { get; set; }
    }
}