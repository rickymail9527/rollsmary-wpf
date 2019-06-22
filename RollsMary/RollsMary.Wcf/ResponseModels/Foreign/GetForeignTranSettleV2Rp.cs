using RollsMary.Data.DataContext.ForeignDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Foreign {

    [DataContract]
    public class GetForeignTranSettleV2Rp : BaseListRp {

        [DataMember]
        public List<GetForeignTranSettleV2Result> wLst { get; set; }
    }
}