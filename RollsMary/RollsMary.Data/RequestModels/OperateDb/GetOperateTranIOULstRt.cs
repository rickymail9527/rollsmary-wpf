using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateTranIOULstRt : BaseListRt {
        [DataMember]
        public long pOperateTranDtlRID { get; set; }
    }
}
