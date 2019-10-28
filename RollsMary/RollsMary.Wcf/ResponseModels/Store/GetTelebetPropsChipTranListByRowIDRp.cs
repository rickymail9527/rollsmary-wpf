using RollsMary.Data.DataContext.SUNERP.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetTelebetPropsChipTranListByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetTelebetPropsChipTranListByRowIDResult> wLst { get; set; }
    }
}