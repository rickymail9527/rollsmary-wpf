using CRM.Data.DataContext.BookingDataContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {

    [DataContract]
    public class SetDocumentRt : BaseListRt {

        [DataMember]
        public List<GetDocumentResult> pDocumentModel { get; set; }

        [DataMember]
        public byte[] pByteFile { get; set; }
    }
}