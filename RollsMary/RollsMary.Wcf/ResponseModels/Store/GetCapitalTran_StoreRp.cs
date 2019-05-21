using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.StoreContext;

namespace RollsMary.Wcf.ResponseModels.Store {

    [DataContract]
    public class GetCapitalTran_StoreRp : BaseListRp {

        [DataMember]
        public List<GetCapitalTran_StoreResult> wLst { get; set; }
    }
}