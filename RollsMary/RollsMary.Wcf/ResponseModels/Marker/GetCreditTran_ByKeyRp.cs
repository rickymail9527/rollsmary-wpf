using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetCreditTran_ByKeyRp : BaseListRp {
        [DataMember]
        public List<GetCreditTran_ByKeyResult> wLst { get; set; }
    }
}