using RollsMary.Data.DataContext.ForeignDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Foreign {

    [DataContract]
    public class SetForeignRp : BaseListRp {

        [DataMember]
        public List<SetForeignResult> wLst { get; set; }
    }
}