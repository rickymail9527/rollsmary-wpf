using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetRollComboRp : BaseListRp {

        [DataMember]
        public List<GetRollComboResult> wLst { get; set; }
    }
}