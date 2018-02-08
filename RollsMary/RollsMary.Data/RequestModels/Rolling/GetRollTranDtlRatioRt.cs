using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetRollTranDtlRatioRt : BaseListRt {

        [DataMember]
        public long pReferRID { get; set; }
    }
}