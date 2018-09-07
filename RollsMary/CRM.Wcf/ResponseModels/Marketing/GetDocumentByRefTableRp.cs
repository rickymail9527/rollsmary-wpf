using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetDocumentByRefTableRp : BaseListRp {
        [DataMember]
        public List<GetDocumentByRefTable_MarketingResult> pLst { get; set; }
    }
}