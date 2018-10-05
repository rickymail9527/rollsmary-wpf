using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {
    [DataContract]
    public class GetBPlayTranCommRateHistoryLstRt : BaseListRt {
        [DataMember]
        public long? pBPlayTranRID { get; set; }
    }
}
