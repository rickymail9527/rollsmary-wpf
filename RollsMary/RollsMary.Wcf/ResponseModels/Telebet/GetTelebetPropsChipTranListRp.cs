using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetPropsChipTranListRp : BaseListRp {
        [DataMember]
        public List<GetTelebetPropsChipTranListResult> wLst { get; set; }
    }
}