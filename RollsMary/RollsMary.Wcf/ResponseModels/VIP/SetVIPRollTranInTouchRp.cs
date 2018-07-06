using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using RollsMary.Data.DataContext.VIPContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    public class SetVIPRollTranInTouchRp : BaseRp {
        [DataMember]
        public SetVIPRollTranInTouchRecordResult wData { get; set; }

    }
}