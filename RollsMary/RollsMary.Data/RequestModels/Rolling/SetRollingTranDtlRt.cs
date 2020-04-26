using RollsMary.Data.DataContext.RollingContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetRollingTranDtlRt : BaseRt {

        [DataMember]
        public List<GetRollTranDtl_ByRowIDResult> pData { get; set; }
    }
}