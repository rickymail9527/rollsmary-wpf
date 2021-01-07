using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {
    [DataContract]
    public class GetOperateTranCountRt : BaseListRt {
        [DataMember]
        public long pHRowID { get; set; }
    }
}
