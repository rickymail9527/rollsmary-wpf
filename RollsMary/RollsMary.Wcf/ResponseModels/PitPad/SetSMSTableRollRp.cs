
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class SetSMSTableRollRp : BaseListRp {

        [DataMember]
        public List<string> wLst { get; set; }
    }
}