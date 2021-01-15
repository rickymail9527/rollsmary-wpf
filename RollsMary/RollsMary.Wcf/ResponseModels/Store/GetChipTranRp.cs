using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.StoreContext;

namespace RollsMary.Wcf.ResponseModels.Store {

    [DataContract]
    public class GetChipTranRp : BaseListRp {

        [DataMember]
        public List<GetChipTranResult> wLst { get; set; }
    }
}