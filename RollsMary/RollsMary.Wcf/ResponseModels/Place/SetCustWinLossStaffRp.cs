using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class SetCustWinLossStaffRp : BaseRp {
        [DataMember]
        public List<SetCustWinLossStaffResult> wLst { get; set; }
    }
}