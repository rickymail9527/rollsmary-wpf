using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {
    [DataContract]
    public class SetCustWinLossTableStaff_ShifCutRt : BaseListRt {
        [DataMember]
        public List<GetCustWinLossTableStaffModel> _pLst;

    }
}
