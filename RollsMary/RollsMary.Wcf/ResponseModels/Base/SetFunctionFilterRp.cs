using RollsMary.Data.DataContext.BaseContext;
using System.Runtime.Serialization;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class SetFunctionFilterRp : BaseListRp {

        [DataMember]
        public List<SetFunctionFilterResult> wLst { get; set; }
    }
}