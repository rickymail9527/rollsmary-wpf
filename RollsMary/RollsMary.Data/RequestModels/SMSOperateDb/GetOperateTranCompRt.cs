using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class GetOperateTranCompRt : BaseListRt {

        [DataMember]
        public long pOperateTranRID { get; set; }
    }
}