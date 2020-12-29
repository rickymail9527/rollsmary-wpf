using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetALLRollComboRp : BaseListRp {

        [DataMember]
        public List<GetALLRollComboResult> wLst { get; set; }
    }
}