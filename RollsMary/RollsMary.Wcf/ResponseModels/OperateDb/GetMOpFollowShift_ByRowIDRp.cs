using RollsMary.Data.DataContext.OperateDbContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetMOpFollowShift_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetMOpFollowShift_ByRowIDResult wLst { get; set; }

    }
}