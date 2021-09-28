using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.StoreContext;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class SetPropsChipTranRp : BaseRp {
        [DataMember]
        public long wData { get; set; }
    }
}