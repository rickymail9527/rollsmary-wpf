using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Report {

    [DataContract]
    public class SetDocumentRt : BaseRt {

        [DataMember]
        public List<GetDocumentResult> pDocumentModel { get; set; }

        [DataMember]
        public byte[] pByteFile { get; set; }
    }
}