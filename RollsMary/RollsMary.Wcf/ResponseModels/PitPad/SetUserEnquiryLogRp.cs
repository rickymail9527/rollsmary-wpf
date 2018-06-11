using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class SetUserEnquiryLogRp : BaseListRp {

        [DataMember]
        public List<SetUserEnquiryLogResult> wLst { get; set; }
    }
}