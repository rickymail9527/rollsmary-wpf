using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Master {
    [DataContract]
    public class SetAuthorSourceRt : OnlyBaseRt {
        [DataMember]
        public List<mSysTableEx> wLst { get; set; }
    }
    [DataContract]
    public class mSysTableEx {
        [DataMember]
        public string wType { get; set; }
        [DataMember]
        public string wDesc { get; set; }
        [DataMember]
        public string wValue { get; set; }
        [DataMember]
        public string wCode { get; set; }
        [DataMember]
        public string wLocationGrp { get; set; }
    }
}
