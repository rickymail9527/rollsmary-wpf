using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class SetDocument_MarketingRp : BaseListRp {

        [DataMember]
        public List<SetDocumentResult> wLst { get; set; }
    }
}