using RollsMary.Data.DataContext.SUNERP.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetDocumentByCategoryDocTypeRp : BaseListRp {
        [DataMember]
        public List<GetDocumentByCategoryDocTypeResult> wLst { get; set; }

        [DataMember]
        public List<byte[]> wByteFileLst { get; set; }

    }
}