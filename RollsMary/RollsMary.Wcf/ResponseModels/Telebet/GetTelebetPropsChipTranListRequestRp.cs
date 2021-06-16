using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetPropsChipTranListRequestRp : BaseListRp {
        [DataMember]
        public List<GetTelebetPropsChipTranListRequestResult> wLst { get; set; }
    }
}