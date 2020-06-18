using CRM.Data.DataContext.ShareContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class SetDocumentRt : BaseRt {
        [DataMember]
        public List<GetDocumentByRowID_ShareResult> pDocument { get; set; }

        [DataMember]
        public byte[] pByteFile { get; set; }
    }
}