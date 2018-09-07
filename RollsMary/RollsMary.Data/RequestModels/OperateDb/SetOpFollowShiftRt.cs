using RollsMary.Data.DataContext.OperateDbContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class SetOpFollowShiftRt : BaseRt {

        [DataMember]
        public List<GetOpFollowShift_ByRowIDResult> pOpFollowShiftLst { get; set; }
        [DataMember]
        public char? pReturnResultSet { get; set; }

    }
}