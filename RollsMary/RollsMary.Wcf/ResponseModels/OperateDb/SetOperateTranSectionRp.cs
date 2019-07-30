using System.Runtime.Serialization;
using RollsMary.Data.DataContext.OperateDbContext;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class SetOperateTranSectionRp : BaseRp {
        [DataMember]
        public GetOperateTranDtlResult wOpeateTranDtlResult { get; set; }
    }
}