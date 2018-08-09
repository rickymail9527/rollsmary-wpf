using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {
    [DataContract]
    public class GetOperateTranCompLstRt : BaseListRt {
        [DataMember]
        public long pOperateTranRID { get; set; }
    }
}
