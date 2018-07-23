using RollsMary.Data.DataContext.RollingContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetRollingTranDtlUpdRt : BaseRt {

        [DataMember]
        public List<GetRollTranDtlForUpdateResult> pData { get; set; }
    }
}