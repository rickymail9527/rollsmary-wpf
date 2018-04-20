using RollsMary.Data.DataContext.ForeignDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Foreign {

    [DataContract]
    public class SetForeignV2Rp : BaseListRp {

        [DataMember]
        public List<SetForeignV2Result> wLst { get; set; }
    }
}