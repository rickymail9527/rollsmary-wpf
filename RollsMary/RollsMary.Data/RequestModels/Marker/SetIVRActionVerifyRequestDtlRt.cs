using RollsMary.Data.DataContext.MarkerContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {
    public class SetIVRActionVerifyRequestDtlRt : BaseRt {
        [DataMember]
        public List<GetIVRActionVerifyRequestDtlByRidResult> pData { get; set; }
    }
}
