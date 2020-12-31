using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetTranList_ByAdmissionIDRp : BaseListRp {
        [DataMember]
        public List<GetTelebetTranList_ByAdmissionIDResult> wLst { get; set; }
    }
}