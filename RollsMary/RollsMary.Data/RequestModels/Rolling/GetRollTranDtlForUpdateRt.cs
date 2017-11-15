using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetRollTranDtlForUpdateRt : BaseListRt {

        [DataMember]
        public long pRollTranTranNo { get; set; }
    }
}