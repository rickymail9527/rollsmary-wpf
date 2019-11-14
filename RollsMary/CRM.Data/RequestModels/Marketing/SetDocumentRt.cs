using CRM.Data.DataContext.MarketingDataContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {

    [DataContract]
    public class SetDocumentRt : BaseListRt {

        [DataMember]
        public List<GetDocumentByRowID_MarketingResult> pDocumentModel { get; set; }

        [DataMember]
        public byte[] pByteFile { get; set; }
    }
}