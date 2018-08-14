using RollsMary.Data.DataContext.IVRContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.IVR {

    [DataContract]
    public class GetIVRActionVerifyRequestDtlRp {
        [DataMember]
        public List<GetIVRActionVerifyRequestDtlResult> wLst { get; set; }
        [DataMember]
        public int? wRecordCount { get; set; }

        [DataMember]
        public string wStatus { get; set; }

        [DataMember]
        public string Guid { get; set; }

        [DataMember]
        public string msg { get; set; }
    }
}