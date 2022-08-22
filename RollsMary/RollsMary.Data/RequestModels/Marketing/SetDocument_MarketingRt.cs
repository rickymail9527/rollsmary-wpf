using RollsMary.Data.DataContext.MarketingContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {

    [DataContract]
    public class SetDocument_MarketingRt : BaseRt {

        [DataMember]
        public List<GetDocumentResult> pDocumentModel { get; set; }

        [DataMember]
        public byte[] pByteFile { get; set; }
    }
}