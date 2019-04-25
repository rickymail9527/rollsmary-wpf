using RollsMary.Share.Models;
using RollsMary.WebAPI.TG.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.TG.Models {

    [DataContract]
    public class SetDocumentRt : BaseRt {

        [DataMember]
        public List<GetDocumentResult> pDocumentModel { get; set; }

        [DataMember]
        public byte[] pByteFile { get; set; }
    }
}
