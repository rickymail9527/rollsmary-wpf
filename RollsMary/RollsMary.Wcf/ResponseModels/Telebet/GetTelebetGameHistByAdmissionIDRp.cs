using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetGameHistByAdmissionIDRp : BaseListRp {
        [DataMember]
        public List<GetTelebetGameHistByAdmissionIDResult> wLst { get; set; }
    }
}