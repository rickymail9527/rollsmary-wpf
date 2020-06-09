using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetDocumentRt : BaseRt {
        [DataMember]
        public List<GetDocumentResult> pDocumentLst { get; set; }

        [DataMember]
        public byte[] pByteFile { get; set; }
    }
}