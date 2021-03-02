using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetPitLocationRp : BaseListRp {
        [DataMember]
        public List<GetPitLocationResult> wLst { get; set; }
    }
}