using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {
    [DataContract]
    public class SetQuickTranRequestRt : BaseListRt {
        [DataMember]
        public List<GetQuickTranRequestByStaffResult> pLst;
    }
}
