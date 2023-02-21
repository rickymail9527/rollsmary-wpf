using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetTranDtlTransferAllTranRp : BaseListRp {
        [DataMember]
        public List<GetTelebetTranDtlTransferAllTranResult> wLst { get; set; }
    }
}