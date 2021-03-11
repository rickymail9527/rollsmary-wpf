using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetUsrCheck_ADAccountRp : BaseListRp {

        [DataMember]
        public List<GetUsrCheck_ADAccountResult> wLst { get; set; }
    }
}