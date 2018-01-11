using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.StoreContext;

namespace RollsMary.Wcf.ResponseModels.Store {

    [DataContract]
    public class SetChipTranMappingRp : BaseListRp {

        [DataMember]
        public List<SetChipTranMappingResult> wLst { get; set; }
    }
}