using RollsMary.Data.DataContext.OperateDbContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateTableHis_ByRowIDRp : BaseListRp {
        [DataMember]
        public GetOperateTableHis_ByRowIDResult wLst { get; set; }
    }
}