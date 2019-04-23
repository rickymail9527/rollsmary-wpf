using RollsMary.Data.DataContext.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetPrintData_IOUTranRp : BaseRp {
        [DataMember]
        public GetPrintData_IOUTranResult wResult { get; set; }
    }
}