using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class GetDocumentByRefRidRp : BaseListRp {

        [DataMember]
        public List<GetDocumentByRefRidResult> wLst { get; set; }

        [DataMember]
        public List<byte[]> wByteFileLst { get; set; }
    }
}