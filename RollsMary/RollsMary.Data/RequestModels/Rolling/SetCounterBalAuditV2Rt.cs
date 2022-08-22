using RollsMary.Data.DataContext.RollingContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetCounterBalAuditV2Rt : BaseRt {

        [DataMember]
        public List<GetCounterBalAuditV2Result> pData { get; set; }
    }
}