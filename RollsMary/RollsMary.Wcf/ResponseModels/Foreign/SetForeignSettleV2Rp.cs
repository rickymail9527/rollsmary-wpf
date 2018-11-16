using RollsMary.Data.DataContext.ForeignDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Foreign {

    [DataContract]
    public class SetForeignSettleV2Rp : BaseListRp {

        [DataMember]
        public List<SetForeignSettleV2Result> wLst { get; set; }
    }
}