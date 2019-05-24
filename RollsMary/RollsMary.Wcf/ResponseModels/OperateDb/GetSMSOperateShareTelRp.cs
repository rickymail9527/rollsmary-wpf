using RollsMary.Data.DataContext.OperateDbContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    public class GetSMSOperateShareTelRp: BaseListRp {
        [DataMember]
        public List<GetSMSOperateShareTelLstResult> wLst { get; set; }
    }
}