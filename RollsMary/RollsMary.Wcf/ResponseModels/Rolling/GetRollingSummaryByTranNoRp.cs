using RollsMary.Data.DataContext.RollingContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetRollingSummaryByTranNoRp : BaseRp {
        [DataMember]
        public GetRollingSummaryByTranNoResult mRollingSummary { get; set; }
    }
}