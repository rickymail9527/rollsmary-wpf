using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {

    [DataContract]
    public class GetDocumentByRowId_ShareRp : BaseListRp {

        [DataMember]
        public List<GetDocumentByRowID_ShareResult> wLst { get; set; }
    }
}