using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {
    [DataContract]
    public class GetOperateTranIOULstRt : BaseListRt {
        [DataMember]
        public long pOperateTranDtlRID { get; set; }
    }
}
