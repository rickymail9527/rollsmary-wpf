using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetRollingTranDtlByTranNoRt : BaseListRt {

        [DataMember]
        public string pTranNo { get; set; }

        [DataMember]
        public long pRowID { get; set; }
    }
}