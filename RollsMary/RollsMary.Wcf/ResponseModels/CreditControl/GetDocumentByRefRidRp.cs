using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetDocumentByRefRidRp : BaseListRp {

        [DataMember]
        public List<GetDocumentByRefRid_CreditResult> wLst { get; set; }

        [DataMember]
        public List<byte[]> wByteFileLst { get; set; }
    }
}