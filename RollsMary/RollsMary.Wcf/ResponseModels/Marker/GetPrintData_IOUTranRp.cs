using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetPrintData_IOUTranRp : BaseRp {
        [DataMember]
        public GetPrintData_IOUTranResult wResult { get; set; }
    }
}