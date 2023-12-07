using RollsMary.Data.DataContext.ForeignDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Foreign {

    [DataContract]
    public class GetForeignTranSettleRp : BaseListRp {

        [DataMember]
        public List<GetForeignTranSettleResult> wLst { get; set; }
    }
}