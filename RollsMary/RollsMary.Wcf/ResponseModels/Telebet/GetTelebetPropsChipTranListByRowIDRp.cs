using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetPropsChipTranListByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetTelebetPropsChipTranListByRowIDResult> wLst { get; set; }
    }
}