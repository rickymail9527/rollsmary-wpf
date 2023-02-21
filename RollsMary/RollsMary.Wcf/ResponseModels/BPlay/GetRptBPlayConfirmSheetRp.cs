using RollsMary.Data.DataContext.BPlayDataContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.BPlay {
    [DataContract]
    public class GetRptBPlayConfirmSheetRp : BaseRp {
        [DataMember]
        public List<GetRptBPlayConfirmSheetResult> wLst { get; set; }
    }
}