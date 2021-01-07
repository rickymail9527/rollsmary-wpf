using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetTranDtlLst_ByAdmissionIDRp : BaseListRp {
        [DataMember]
        public List<GetTelebetTranDtlLst_ByAdmissionIDResult> wLst { get; set; }
    }
}