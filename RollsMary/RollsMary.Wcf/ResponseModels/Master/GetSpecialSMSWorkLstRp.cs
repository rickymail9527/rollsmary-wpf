using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetSpecialSMSWorkLstRp : BaseListRp {

        [DataMember]
        public List<GetSpecialSMSWorkLstResult> wLst { get; set; }
    }
}