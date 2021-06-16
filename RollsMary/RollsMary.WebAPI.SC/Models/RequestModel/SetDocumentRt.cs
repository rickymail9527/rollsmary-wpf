using RollsMary.Share.Models;
using RollsMary.WebAPI.SC.DataContext.ApiSCDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SC.Models.RequestModel {

    [DataContract]
    public class SetDocumentRt : BaseRt {

        [DataMember]
        public List<GetDocumentResult> pDocumentModel { get; set; }

        [DataMember]
        public byte[] pByteFile { get; set; }
    }
}