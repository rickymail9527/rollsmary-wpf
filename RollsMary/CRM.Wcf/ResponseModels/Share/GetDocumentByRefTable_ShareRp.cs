using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetDocumentByRefTable_ShareRp : BaseRp {
        [DataMember]
        public List<GetDocumentByRefTable_ShareResult> wLst { get; set; }
    }
}