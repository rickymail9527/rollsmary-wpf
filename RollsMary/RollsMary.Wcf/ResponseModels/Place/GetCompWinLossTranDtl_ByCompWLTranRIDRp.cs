using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetCompWinLossTranDtl_ByCompWLTranRIDRp : BaseListRp {
        [DataMember]
        public List<GetCompWinLossTranDtl_ByCompWLTranRIDResult> wLst { get; set; }
    }
}