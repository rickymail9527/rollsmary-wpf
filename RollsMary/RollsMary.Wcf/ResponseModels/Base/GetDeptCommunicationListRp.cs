using RollsMary.Data.DataContext.BaseContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Base {
    public class GetDeptCommunicationListRp : BaseListRp {
        [DataMember]
        public List<GetDeptCommunicationListResult> wLst { get; set; }
    }
}