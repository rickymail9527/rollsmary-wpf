using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetDocumentByCategoryTypeRp : BaseListRp {

        [DataMember]
        public List<GetDocumentByCategoryTypeResult> wLst { get; set; }

        [DataMember]
        public List<byte[]> wByteFileLst { get; set; }
    }
}