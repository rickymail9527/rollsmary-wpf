using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetDocumentByRefTable_ShareRp : BaseListRp {
        [DataMember]
        public List<GetDocumentByRefTable_ShareResult> pLst { get; set; }
    }
}