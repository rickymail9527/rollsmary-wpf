using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using RollsMary.Data.DataContext.VIPContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    public class GetVIPRollTranInTouchRp : BaseListRp {
        [DataMember]
        public GetVIPRollTranInTouchResult wRollTranInTouch { get; set; }

        [DataMember]
        public List<GetVIPServiceStaffResult> wStaffLst { get; set; }

        [DataMember]
        public List<GetVIPInTouchAgentIdentityResult> wAgentIdentityLst { get; set; }
    }
}