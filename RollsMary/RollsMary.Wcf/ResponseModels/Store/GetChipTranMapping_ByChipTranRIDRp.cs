using RollsMary.Data.DataContext.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {

    [DataContract]
    public class GetChipTranMapping_ByChipTranRIDRp : BaseListRp {

        [DataMember]
        public List<GetChipTranMapping_ByChipTranRIDResult> wLst { get; set; }
    }
}