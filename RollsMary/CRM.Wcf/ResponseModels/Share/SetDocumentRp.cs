using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class SetDocumentRp : BaseRp {
        [DataMember]
        public List<SetDocumentResult> wLst { get; set; }
    }
}