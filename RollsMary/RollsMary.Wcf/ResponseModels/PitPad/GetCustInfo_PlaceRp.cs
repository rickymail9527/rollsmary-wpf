using RollsMary.Data.DataContext.PitPadContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.PitPad {
    public class GetCustInfo_PlaceRp : BaseListRp {
        [DataMember]
        public List<SC_GetCustInfoResult> wLst { get; set; }
    }
}