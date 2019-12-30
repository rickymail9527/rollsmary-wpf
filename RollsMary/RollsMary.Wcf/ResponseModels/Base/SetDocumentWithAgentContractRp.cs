using RollsMary.Data.DataContext.BaseContext;
using System.Runtime.Serialization;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class SetDocumentWithAgentContractRp : BaseListRp {

        [DataMember]
        public List<SetDocumentResult> wLst { get; set; }
    }
}