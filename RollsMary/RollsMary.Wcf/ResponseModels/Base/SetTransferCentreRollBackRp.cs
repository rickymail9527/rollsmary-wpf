using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class SetTransferCentreRollBackRp : BaseListRp {

        [DataMember]
        public List<SetTransferCentreRollBackResult> wRollBackLst { get; set; }
    }
}