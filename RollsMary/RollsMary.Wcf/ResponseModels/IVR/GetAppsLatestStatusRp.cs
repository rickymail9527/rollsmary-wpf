using RollsMary.Data.DataContext.IVRContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.IVR {
    [DataContract]
    public class GetAppsLatestStatusRp {
        [DataMember]
        public string wStatus { get; set; }

        [DataMember]
        public string Guid { get; set; }

        [DataMember]
        public string msg { get; set; }

        [DataMember]
        public List<SC_SetRequestIDResult> _RequestIDLst { get; set; }
    }
}