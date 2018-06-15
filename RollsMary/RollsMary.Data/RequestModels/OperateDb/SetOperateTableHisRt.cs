using RollsMary.Data.DataContext.OperateDbContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class SetOperateTableHisRt : BaseRt {
        [DataMember]
        public List<GetOperateTableHis_ByRowIDResult> pOperateTableHisLst { get; set; }
    }
}
