using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using RollsMary.Data.DataContext.VIPContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    public class SetTipsTranRp : BaseRp {
        [DataMember]
        public SetTipsTranResult wData { get; set; }

    }
}