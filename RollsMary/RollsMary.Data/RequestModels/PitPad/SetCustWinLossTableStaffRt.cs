using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {
    [DataContract]
    public class SetCustWinLossTableStaffRt : BaseListRt {
        [DataMember]
        public List<GetCustWinLossTableStaffModel> _pLst;

    }
}
