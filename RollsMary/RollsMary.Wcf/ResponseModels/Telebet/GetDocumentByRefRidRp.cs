using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetDocumentByRefRidRp : BaseListRp {

        [DataMember]
        public List<Data.DataContext.SUNERP.TelebetContext.GetDocumentByRefRidResult> wLst { get; set; }
    }
}