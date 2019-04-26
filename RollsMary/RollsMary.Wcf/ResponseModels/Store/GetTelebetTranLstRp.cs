using RollsMary.Data.DataContext.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetTelebetTranLstRp : BaseListRp {
        [DataMember]
        public List<GetTelebetTranLstResult> wLst { get; set; }
    }
}