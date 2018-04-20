
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class SetSMSTableRollRp : BaseListRp {

        [DataMember]
        public List<string> wLst { get; set; }
    }
}