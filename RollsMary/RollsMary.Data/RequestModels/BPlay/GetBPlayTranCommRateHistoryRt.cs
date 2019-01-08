using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {
    [DataContract]
    public class GetBPlayTranCommRateHistoryRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; } = 0;
    }
}
