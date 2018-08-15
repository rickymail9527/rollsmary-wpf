using RollsMary.Data.DataContext.IVRContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.IVR {

    [DataContract]
    public class GetIVRActionVerifyRequestByRowIDRp {
        [DataMember]
        public GetIVRActionVerifyRequestByRowIDResult wLst { get; set; }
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