using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class GetDocumentByCategoryType_MarketingRp : BaseListRp {

        [DataMember]
        public List<GetDocumentByCategoryType_MarketingResult> wLst { get; set; }

        [DataMember]
        public List<byte[]> wByteFileLst { get; set; }
    }
}