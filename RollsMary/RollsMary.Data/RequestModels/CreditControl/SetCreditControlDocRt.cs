using RollsMary.Data.DataContext.CreditControlContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels {

    [DataContract]
    public class SetCreditControlDocRt : BaseRt {

        [DataMember]
        public List<GetCreditControlAgentDocumentResult> pDocumentModel { get; set; }

        [DataMember]
        public byte[] pByteFile { get; set; }
    }
}