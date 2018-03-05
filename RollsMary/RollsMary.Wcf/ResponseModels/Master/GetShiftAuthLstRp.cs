using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetShiftAuthLstRp : BaseListRp {

        [DataMember]
        public List<GetShiftAuthListResult> wLst { get; set; }
    }
}