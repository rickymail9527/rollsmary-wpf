using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetIOUTran_Base_GroupIOURp : BaseListRp {

        [DataMember]
        public List<GetIOUTran_Base_GroupIOUResult> wLst { get; set; }
    }
}