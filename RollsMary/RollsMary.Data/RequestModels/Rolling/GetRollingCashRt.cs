using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetRollingCashRt : BaseListRt {

        [DataMember]
        public long? pRollTranDtlRID { get; set; }
    }
}