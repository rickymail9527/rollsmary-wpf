using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {
    [DataContract]
    public class GetOperateTranCustHisLstRt : BaseListRt {
        [DataMember]
        public long pOperateTranRID { get; set; }
    }
}
