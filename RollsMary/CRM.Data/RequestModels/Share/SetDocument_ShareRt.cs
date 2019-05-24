using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {

    [DataContract]
    public class SetDocument_ShareRt : BaseListRt {

        [DataMember]
        public List<GetDocumentByRowID_ShareResult> pDocumentModel { get; set; }

        [DataMember]
        public byte[] pByteFile { get; set; }
    }
}