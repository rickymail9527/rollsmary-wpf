using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetDocumentLstByRefRIDRt : BaseListRt {

        [DataMember]
        public List<GetDocumentLstByRefRIDResult> pRefRIDLst { get; set; }

        [DataMember]
        public string pCategory { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pSizeType { get; set; }
    }
}