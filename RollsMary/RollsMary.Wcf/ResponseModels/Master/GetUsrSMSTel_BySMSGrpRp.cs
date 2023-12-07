using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetUsrSMSTel_BySMSGrpRp : BaseListRp {

        [DataMember]
        public List<GetUsrSMSTel_BySMSGrpResult> wLst { get; set; }
    }
}