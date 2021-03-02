using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Data.Linq;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class OP_SetDocumentRt : BaseRt {

        [DataMember]
        public List<OpDocumentModel> pDocumentModel { get; set; }
        [DataMember]
        public byte[] pByteFile { get; set; }

        [DataMember]
        public char pFromRollex { get; set; }

        [DataMember]
        public string pNonceToken { get; set; }

    }
}