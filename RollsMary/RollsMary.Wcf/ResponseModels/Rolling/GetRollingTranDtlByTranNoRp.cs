using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class GetRollingTranDtlByTranNoRp : BaseListRp {

        [DataMember]
        public List<GetRollTranDtlByTranNoResult> wLst { get; set; }
    }
}