using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.MarkerContext;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetIOUTran_ReturnRp : BaseRp {
        [DataMember]
        public List<GetIOUTran_ReturnResult> wLst { get; set; }
    }
}