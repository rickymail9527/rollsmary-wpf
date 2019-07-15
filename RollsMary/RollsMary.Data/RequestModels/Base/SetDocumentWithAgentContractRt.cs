using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class SetDocumentWithAgentContractRt : BaseRt {

        [DataMember]
        public List<GetDocumentResult> pDocumentModel { get; set; }

        [DataMember]
        public byte[] pByteFile { get; set; }

        [DataMember]
        public List<GetAgentContractResult> pAgentContractModel { get; set; }

    }
}