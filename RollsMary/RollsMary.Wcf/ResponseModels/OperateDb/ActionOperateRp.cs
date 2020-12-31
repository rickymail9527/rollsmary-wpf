using RollsMary.Data.DataContext.OperateDbContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class ActionOperateRp: BaseRp {
        [DataMember]
        public GetOperateTranDtlResult wOpeateTranDtlResult;

        [DataMember]
        public long? wDtlRID;
    }
}