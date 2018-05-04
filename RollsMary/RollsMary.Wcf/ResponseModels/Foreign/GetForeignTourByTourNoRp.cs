using RollsMary.Data.DataContext.ForeignDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Foreign {

    [DataContract]
    public class GetForeignTourByTourNoRp : BaseListRp {

        [DataMember]
        public List<GetForeignTourByTourNoResult> wLst { get; set; }
    }
}