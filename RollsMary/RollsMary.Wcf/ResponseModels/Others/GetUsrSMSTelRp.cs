using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetUsrSMSTelRp : BaseListRp {
        [DataMember]
        public List<GetUsrSMSTelResult> wLst { get; set; }
    }
}