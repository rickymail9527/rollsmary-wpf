using System.Runtime.Serialization;
using RollsMary.Data.DataContext.StoreContext;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetIOUTran_ByRowID_StoreRp : BaseRp {
        [DataMember]
        public GetIOUTran_ByRowID_StoreResult wLst { get; set; }
    }
}