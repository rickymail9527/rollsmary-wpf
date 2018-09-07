using RollsMary.Data.DataContext.OperateDbContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOpFollowShift_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetOpFollowShift_ByRowIDResult wLst { get; set; }

    }
}