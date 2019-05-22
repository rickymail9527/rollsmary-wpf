using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTeleBetGameRollingHistByAdmissionIDRp : BaseListRp {
        [DataMember]
        public List<GetTeleBetGameRollingHistByAdmissionIDResult> wLst { get; set; }
    }
}