using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class GetDocumentByRowIDRp : BaseListRp {

        [DataMember]
        public List<GetDocumentByRowID_MarketingResult> wLst { get; set; }
    }
}