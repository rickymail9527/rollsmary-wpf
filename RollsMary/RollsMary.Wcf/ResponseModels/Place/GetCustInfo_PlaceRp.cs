using RollsMary.Data.DataContext.PlaceContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Place {
    public class GetCustInfo_PlaceRp : BaseListRp {
        [DataMember]
        public List<SC_GetCustInfoResult> wLst { get; set; }
    }
}