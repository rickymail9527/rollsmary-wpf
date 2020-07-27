using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;
using RollsMary.Data.DataContext.SUNERP.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetBlackListInfoByMatchKeyV2Rp : BaseListRp {
        [DataMember]
        public List<GetBlackListInfoByMatchKeyV2Result> wLst { get; set; }
    }
}