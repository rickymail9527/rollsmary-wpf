using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateTranCountRt : BaseListRt {
        [DataMember]
        public long pHRowID { get; set; }
    }
}
