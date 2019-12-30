
using RollsMary.Data.DataContext.VIPContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    public class GetVIPServiceDtlByLstFilterRp : BaseListRp {
        [DataMember]
        public List<GetVIPServiceDtlByLstFilterResult> wLst { get; set; }

    }
}