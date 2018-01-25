using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetCustWinLossTableStaff_ShifCutRp : SetBaseRp {
        [DataMember]
        public List<GetCustWinLossTableStaff_ShifCutResult> wLst { get; set; }
    }
}