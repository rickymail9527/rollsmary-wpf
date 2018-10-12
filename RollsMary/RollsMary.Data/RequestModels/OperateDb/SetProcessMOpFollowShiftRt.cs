using RollsMary.Data.DataContext.OperateDbContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class SetProcessMOpFollowShiftRt : BaseRt {

        [DataMember]
        public List<GetMOpFollowShift_ByRowIDResult> pMOpFollowShiftLst { get; set; }
        [DataMember]
        public char? pReturnResultSet { get; set; }

    }
}
