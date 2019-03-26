using RollsMary.Data.DataContext.OperateDbContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateTranCompLstRp : BaseListRp {
        [DataMember]
        public List<GetOperateTranCompLstResult> wLst { get; set; }
    }
}