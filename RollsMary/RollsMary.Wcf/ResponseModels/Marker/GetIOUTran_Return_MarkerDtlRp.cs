using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.MarkerContext;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetIOUTran_Return_MarkerDtlRp : BaseRp {
        [DataMember]
        public List<GetIOUTran_Return_MarkerDtlResult> wLst { get; set; }
    }
}