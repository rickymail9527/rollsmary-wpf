using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    [DataContract]
    public class GetDocumentForVIPRp : BaseRp {
        [DataMember]
        public List<GetDocumentForVIPResult> wLst { get; set; }
    }
}