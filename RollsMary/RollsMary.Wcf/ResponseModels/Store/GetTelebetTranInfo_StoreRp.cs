using RollsMary.Data.DataContext.StoreContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetTelebetTranInfo_StoreRp : BaseListRp {
        [DataMember]
        public GetTelebetTranInfo_StoreResult wData { get; set; }
    }
}