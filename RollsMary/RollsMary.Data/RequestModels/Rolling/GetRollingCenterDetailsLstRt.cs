using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    public class GetRollingCenterDetailsLstRt : BaseListRt {
        [DataMember]
        public List<RollingCentreGuidModel> pGuidBatch { get; set; }

    }
}
