using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetGiftRp : BaseListRp {

        [DataMember]
        public List<GetGiftResult> wLst { get; set; }
    }
}