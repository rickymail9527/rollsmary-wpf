
using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetSMSCustWinLossRemarkRp : BaseListRp {

        [DataMember]
        public List<GetSMSCustWinLossRemarkResult> wLst { get; set; }
    }
}