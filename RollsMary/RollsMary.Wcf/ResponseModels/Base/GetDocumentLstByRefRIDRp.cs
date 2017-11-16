using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetDocumentLstByRefRIDRp : BaseListRp {

        [DataMember]
        public List<GetDocumentLstByRefRIDResult> wLst { get; set; }

    }
}