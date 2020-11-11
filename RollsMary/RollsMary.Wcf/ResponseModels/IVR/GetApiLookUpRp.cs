using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.IVR {
    [DataContract]
    public class GetApiLookUpRp {
        [DataMember]
        public string code { get; set; }

        [DataMember]
        public string msg { get; set; }

        [DataMember]
        public List<GetApiLookUpRpModel> wLst { get; set; }
    }
}