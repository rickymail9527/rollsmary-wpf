using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.IVR {
    [DataContract]
    public class GetApiLookUpRt : BaseIVRListRt {
        [DataMember]
        public List<GetApiLookUpRtModel> pDataLst { get; set; }
    }
}
